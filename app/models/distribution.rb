# frozen_string_literal: true

# A Linux Distribution
class Distribution < ApplicationRecord
  has_many :repositories, dependent: :destroy
  has_many :packages, through: :repositories
  has_many :categories, -> { distinct }, through: :packages

  validates :name, :obs_repo_names, presence: true

  def sync
    repositories.where.not(type: 'UpdateinfoRepository').find_each(&:sync)
    repositories.where(type: 'UpdateinfoRepository').find_each(&:sync)
  end

  def purge
    repositories.find_each(&:purge)
  end
end

# == Schema Information
#
# Table name: distributions
#
#  id             :bigint           not null, primary key
#  name           :string
#  obs_repo_names :string
#  url            :string
#  created_at     :datetime         not null
#  updated_at     :datetime         not null
#
