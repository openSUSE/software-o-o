# frozen_string_literal: true

class Category < ApplicationRecord
  has_and_belongs_to_many :packages
  validates :name, presence: true

  # Returns Category that occur at least 3 times in packages in this category.
  def related
    packages.map(&:categories).flatten.tally.reject { |k, v| v < 3 || k == self }.keys
  end

  def icon
    { Game: 'fa-gamepad',
      Development: 'fa-code',
      Education: 'fa-graduation-cap',
      Science: 'fa-microscope',
      Multimedia: 'fa-circle-play',
      Graphics: 'fa-image',
      Office: 'fa-file-lines',
      Network: 'fa-wifi',
      Settings: 'fa-gear',
      Utility: 'fa-screwdriver-wrench' }.with_indifferent_access[name] || 'fa-layer-group'
  end
end

# == Schema Information
#
# Table name: categories
#
#  id         :bigint           not null, primary key
#  name       :string
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
