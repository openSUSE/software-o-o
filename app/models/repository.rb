# frozen_string_literal: true

class Repository < ApplicationRecord
  belongs_to :distribution
  has_many :packages, dependent: :destroy
  has_many :patches, through: :packages
  has_many_attached :repodata_files

  validates :url, presence: true
  validates :url, uniqueness: { scope: :distribution }

  def purge
    repodata_files.find_each(&:purge)
    packages.delete_all
  end

  private

  # Turns primary.xml <package> elements into a Package
  # https://github.com/openSUSE/libzypp/tree/master/zypp/zypp/parser/yum/schema
  def sync_primary
    primary_xml.elements('package').each do |package_hash|
      package_hash.deep_symbolize_keys!
      package = packages.find_or_initialize_by(name: package_hash[:name])
      logger.info "skipping primary data sync to #{cache_key}/#{package.name}" if package.repository_revision == revision
      next if package.repository_revision == revision

      package_hash[:arch] = [package_hash[:arch]] if package_hash[:arch].is_a?(String)
      package_attributes = package_hash.slice(:name, :url, :summary, :description)
      package_attributes[:license] = package_hash.dig(:format, :'rpm:license')
      package_attributes[:version] = package_hash.dig(:version, :ver)
      package_attributes[:release] = package_hash.dig(:version, :rel)
      package_attributes[:architectures] = (package_hash[:arch] + package.architectures).uniq.compact
      package_attributes[:source_rpm] = package_hash.dig(:format, :'rpm:sourcerpm')
      package_attributes[:size_installed] = package_hash.dig(:size, :installed)
      package_attributes[:size_package] = package_hash.dig(:size, :package)
      package_attributes[:build_time] = package_hash.dig(:time, :build)
      package_attributes[:location] = package_hash.dig(:location, :href)
      package_attributes[:repository_revision] = revision

      package.assign_attributes(package_attributes.compact)
      next unless package.changed?

      logger.info "synced primary data to #{cache_key}/#{package.name}"
      package.save!
    end

    # FIXME: This should be "soft delete" so we can show deleted packages...
    packages.where.not(repository_revision: revision).delete_all

    nil
  end

  # Turns updateinfo.xml <update> elements into a Patch
  def sync_updateinfo
    updateinfo_xml.elements('update').each do |update_hash|
      update_hash.deep_symbolize_keys!

      package_hashes = if update_hash[:pkglist][:collection][:package].is_a?(Array)
                         update_hash[:pkglist][:collection][:package]
                       else
                         [update_hash[:pkglist][:collection][:package]]
                       end

      package_hashes.each do |package_hash|
        # we don't track src packages
        next if package_hash[:arch] == 'src'

        package = packages.find_by(name: package_hash[:name], repository_revision: revision)

        unless package
          logger.info("WARNING: updateinfo.xml <update> element for a package that does not exist: #{cache_key} / #{package_hash[:name]}")
        end
        next unless package

        # FIXME: handle
        # - "release"? as in<package epoch="0" version="1.10" release="lp155.4.4.1">
        # - issues as in package_hash[:references]
        patch = package.patches.find_or_initialize_by(name: update_hash[:id])
        patch.name = update_hash[:id]
        patch.kind = update_hash[:type]
        patch.created_at = Time.at(update_hash[:issued][:date].to_i).utc.to_datetime
        patch.assign_attributes(update_hash.slice(:title, :severity, :status, :description))
        next unless patch.changed?

        logger.info "synced updateinfo data to #{patch.name}"
        patch.save!
      end
    end

    nil
  end

  # Enhances Package data from appdata.xml <component> elements
  # https://www.freedesktop.org/software/appstream/docs/chap-Metadata.html
  def sync_appdata
    appdata_xml.search('component').each do |component|
      package_name = component.search('pkgname').first.text
      package = packages.find_by(name: package_name, repository_revision: revision)
      next unless package

      summary = component.search('summary').first&.text
      title = component.search('name').first&.text
      description = component.search('description').first&.to_html
      description = description.gsub('<description>', '').gsub('</description>', '') if description
      package.assign_attributes({ title: title, summary: summary, description: description }.compact)

      screenshots = component.search('screenshots/screenshot/image').map(&:text)
      CacheScreenshotJob.perform_later(package.id, screenshots) if screenshots&.any?

      categories = component.search('categories/category').map(&:text)
      categories.compact.each do |category|
        category = category.gsub('X-', '')
        category = 'yast' if category.starts_with?('SuSE-YaST-')
        category = category.titleize
        category = category.gsub('Yast', 'YaST')
        category = 'Multimedia' if %w[AudioVideo Audio Video].include?(category)
        package.categories << Category.find_or_create_by(name: category)
      end

      next unless package.changed?

      logger.info "synced appdata data to #{cache_key}/#{package.name}"
      # having appdata makes a package more "important" while searching
      package.appstream = true
      package.increment('weight')
      package.save!
    end

    nil
  end

  # GET's repomd.xml, attach it to repodata_files, update `:revision`
  # No caching, repomd.xml can change at any time.
  def fetch_repomd_xml
    repomod_url = [url, 'repodata', 'repomd.xml'].join('/')
    response = http_connection(url: repomod_url).get
    raise "Could not fetch #{repomod_url}" unless response.success?

    repomd_revision = Xmlhash.parse(response.body)['revision']
    filename = "#{repomd_revision}-repomd.xml"

    return true if repodata_files_blobs.find_by(filename: filename)

    filepath = Rails.root.join('tmp', 'file-cache', "#{id}-#{filename}")
    File.binwrite(filepath, response.body)
    repodata_files.attach(io: File.open(filepath), filename: filename, content_type: response.headers['content-type'])
    File.delete(filepath)

    logger.info "Fetched repomd.xml (#{repomd_revision})"
    update!(revision: "#{cache_key}/#{repomd_revision}")
  end

  # repomod.xml is the repostory index file, it points to all other files
  def repomd_xml
    raise _('No repomd.xml, run fetch_repodata_files') unless revision

    filename = "#{revision.gsub("#{cache_key}/", '')}-repomd.xml"
    xmlhash_blob(filename)
  end

  # primary.xml contains metadata of binary packages (thik RPM meta data)
  def primary_xml
    filename = blob_filename_from_repomd_xml('primary')
    if filename
      xmlhash_blob(filename)
    else
      logger.info 'Could not find primary.xml in repomd.xml'
      Xmlhash.parse('<xml></xml>')
    end
  end

  # appdata.xml contains enhanced information about binary packages (think screenshots, icons, categories etc.)
  def appdata_xml
    filename = blob_filename_from_repomd_xml('appdata')
    if filename
      nokogiri_blob(filename)
    else
      Nokogiri::XML('<xml></xml>')
    end
  end

  # updateinfo.xml containts all the information about package updates
  def updateinfo_xml
    filename = blob_filename_from_repomd_xml('updateinfo')
    if filename
      xmlhash_blob(filename)
    else
      Xmlhash.parse('<xml></xml>')
    end
  end

  def xmlhash_blob(filename)
    blob = repodata_files_blobs.find_by(filename: filename)
    if blob
      Xmlhash.parse(blob.download)
    else
      logger.info "Could not find #{filename} in xmlhash_blob->repodata_files_blobs"
      Xmlhash.parse('<xml></xml>')
    end
  end

  # Uses Nokogiri::XML because the XML structure of appdata is way more complex
  # and includes HTML inside XML tags.
  def nokogiri_blob(filename)
    blob = repodata_files_blobs.find_by(filename: filename)
    if blob
      Nokogiri::XML(blob.download)
    else
      logger.info "Could not find #{filename} in nokogiri_blob->repodata_files_blobs"
      Nokogiri::XML('<xml></xml>')
    end
  end

  def blob_filename_from_repomd_xml(name)
    matching_data_elements = repomd_xml.elements('data').find { |element| element['type'] == name }
    return matching_data_elements['location']['href'].split('/').last if matching_data_elements

    logger.info "Could not find #{name}.xml in repomd.xml of #{cache_key}"
    nil
  end

  def fetch_by_type(type:)
    filename = blob_filename_from_repomd_xml(type)
    return false unless filename
    return true if repodata_files_blobs.find_by(filename: filename)

    file_url = [url, 'repodata', filename].join('/')
    response = http_connection(url: file_url).get
    raise "Could not fetch #{file_url}" unless response.success?

    filepath = Rails.root.join('tmp', 'file-cache', "#{id}-#{filename}")
    File.binwrite(filepath, uncompress_gzip(response.body)) if filename.end_with?('.gz')
    File.binwrite(filepath, Zstd.decompress(response.body)) if filename.end_with?('.zst')

    repodata_files.attach(io: File.open(filepath), filename: filename, content_type: response.headers['content-type'])
    File.delete(filepath)

    logger.info "Fetched #{type}.xml"
  end

  def http_connection(url:)
    Faraday.new(url) do |conn|
      conn.headers['User-Agent'] = 'software.opensuse.org'
      conn.use Faraday::FollowRedirects::Middleware
    end
  end

  # NOTE: Can't use the gzip Faraday middleware, it only considers the Content-Encoding header.
  #       But mirrors serve the gzip files, not the content of the repomd files encoded in gzip.
  #       So they only set the header "content-type"=>"application/x-gzip"...
  def uncompress_gzip(body)
    io = StringIO.new(body)
    gzip_reader = Zlib::GzipReader.new(io, encoding: 'ASCII-8BIT')
    gzip_reader.read
  end
end

# == Schema Information
#
# Table name: repositories
#
#  id              :bigint           not null, primary key
#  revision        :string
#  type            :string
#  url             :string
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  distribution_id :bigint
#
# Indexes
#
#  index_repositories_on_distribution_id  (distribution_id)
#
