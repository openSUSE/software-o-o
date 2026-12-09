# frozen_string_literal: true

# A Repository where updates are split into another repository. Think:
# - https://download.opensuse.org/distribution/leap/15.6/repo/oss/
#   which serves only primary.xml and appdata.xml
# - https://download.opensuse.org/update/leap/15.6/oss/
#   which serves only updateinfo.xml
class SplitRepository < Repository
  def sync
    fetch_repomd_xml
    fetch_by_type(type: 'primary')
    fetch_by_type(type: 'appdata')
    sync_primary
    sync_appdata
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
