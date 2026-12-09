# frozen_string_literal: true

# A Repository that serves packages and updates combined. Think:
# https://download.opensuse.org/distribution/leap/16.1/repo/oss/
# which serves primary.xml, appdata.xml and updateinfo.xml
class CombinedRepository < Repository
  def sync
    # repomod.xml is the repostory index file, it points to all other files
    fetch_repomd_xml
    # Each Repository has at least primary.xml...
    fetch_by_type(type: 'primary')
    # ...and possibly appdata.xml...
    fetch_by_type(type: 'appdata')
    fetch_by_type(type: 'updateinfo')
    sync_primary
    sync_appdata
    sync_updateinfo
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
