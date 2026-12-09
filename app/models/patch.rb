# frozen_string_literal: true

class Patch < ApplicationRecord
  belongs_to :package
  has_many :issues, dependent: :destroy
  enum :status, { stable: 0, retracted: 1 }

  validates :name, uniqueness: { scope: :package }
end

# == Schema Information
#
# Table name: patches
#
#  id          :bigint           not null, primary key
#  description :text
#  kind        :string
#  name        :string
#  severity    :string
#  status      :integer
#  title       :string
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#  package_id  :bigint
#
# Indexes
#
#  index_patches_on_package_id  (package_id)
#
