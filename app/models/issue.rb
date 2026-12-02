# frozen_string_literal: true

class Issue < ApplicationRecord
end

# == Schema Information
#
# Table name: issues
#
#  id         :bigint           not null, primary key
#  href       :text
#  kind       :string
#  name       :string
#  title      :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  patch_id   :bigint
#
# Indexes
#
#  index_issues_on_patch_id  (patch_id)
#
