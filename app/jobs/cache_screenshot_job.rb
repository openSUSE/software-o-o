# frozen_string_literal: true

# Fetches one or more screenshots from an array of urls and attaches it to a Package
class CacheScreenshotJob < ApplicationJob
  def perform(package_id, screenshot_urls = [])
    package = Package.find_by(id: package_id)
    return unless package

    screenshot_urls.each do |url|
      # FIXME: We get empty screenshot URLs from appdata.xml somehow
      next if url.empty?

      filename = File.basename(URI.parse(url).path)

      # Do not re-download screenshots...
      blob = package.screenshots_blobs.find_by(filename: filename)
      next if blob

      begin
        response = http_connection(url: url).get
      rescue Faraday::ConnectionFailed, Faraday::SSLError
        logger.info "Could not fetch #{filename} from #{url}"
        next
      end

      unless response.success?
        logger.info "Could not fetch #{filename} from #{url}"
        next
      end

      if response.headers['content-type'].starts_with('image/')
        filepath = Rails.root.join('tmp', 'file-cache', filename)
        File.binwrite(filepath, response.body)
        package.screenshots.attach(io: File.open(filepath), filename: filename, content_type: response.headers['content-type'])
      else
        logger.info "Non-image content-type (#{response.headers['content-type']}) found for #{url}"
      end
    end

    # purge old screenshots
    screenshot_filenames = screenshot_urls.map { |url| File.basename(URI.parse(url).path) }
    package.screenshots_blobs.where.not(filename: screenshot_filenames).find_each do |blob|
      blob.attachments.map(&:purge)
    end

    package.increment('weight', package.screenshots_attachments.count)
    package.save
  end

  private

  # This Faraday connection uses a transparent file cache located in 'tmp/http-cache'
  def http_connection(url:)
    Faraday.new(url) do |conn|
      store = ActiveSupport::Cache.lookup_store(:file_store, Rails.root.join('tmp/http-cache'))

      conn.headers['User-Agent'] = 'software.opensuse.org'
      conn.use Faraday::FollowRedirects::Middleware
      conn.use :http_cache, store: store, serializer: Marshal
    end
  end
end
