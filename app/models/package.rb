# frozen_string_literal: true

# A binary package of a Linux distribution repository
class Package < ApplicationRecord
  belongs_to :repository
  has_many :patches, dependent: :destroy
  has_and_belongs_to_many :categories, -> { distinct }
  has_one :distribution, through: :repository
  has_many_attached :screenshots
  has_many_attached :icons

  validates :name, :release, :architectures, :license, presence: true
  validates :name, uniqueness: { scope: :repository }
  serialize :architectures, type: Array, coder: YAML

  SUPPORT_PACKAGE_NAME_PARTS = ['-branding-', '-extension-', '-plugin-', '-plugins-',
                                '-trans-', '-translations-', '-traineddata-'].freeze
  SUPPORT_PACKAGE_NAME_ENDINGS = ['-32bit', '-data', '-devel', '-devel-static', '-doc', '-docs', '-docs-html', '-debug',
                                  '-compat', '-api', '-addons',
                                  '-font', '-fonts', '-extra', '-extras', 'extension', '-extensions', '-example', '-examples',
                                  '-headers', '-imports', '-icons', '-javadoc',
                                  '-lang', '-lib', '-libs', '-locale', '-module', '-modules',
                                  '-plugin', '-plugins', '-schema', '-schemas', '-source', '-src', '-support', '-systemd',
                                  '-test', '-testresults', '-tests', '-testsuite', '-theme', '-themes', '-translations',
                                  '-wallpaper', '-wallpapers'].freeze
  SUPPORT_PACKAGE_NAME_BEGINNINGS = ['system-', 'php8-', 'php7-', 'aws-sdk-', 'ocaml-', 'aspell-',
                                     'patterns-', 'cross-', 'myspell-', 'libqt5-', 'maven-',
                                     'typelib-', 'qt6-', 'ruby2.5-', 'ghc-', 'perl-', 'python3-', 'texlive-'].freeze

  before_create :add_main_package_weight

  scope :with_screenshots, -> { joins(:screenshots_attachments).distinct }
  scope :without_screenshots, -> { left_joins(:screenshots_attachments).where(screenshots_attachments: { id: nil }).distinct }

  def title
    read_attribute(:title) || name
  end

  def main_package?
    SUPPORT_PACKAGE_NAME_PARTS.each do |part|
      return false if name.include?(part)
    end

    SUPPORT_PACKAGE_NAME_BEGINNINGS.each do |beginning|
      return false if name.starts_with?(beginning)
    end

    SUPPORT_PACKAGE_NAME_ENDINGS.each do |ending|
      return false if name.ends_with?(ending)
    end

    true
  end

  private

  def add_main_package_weight
    increment('weight') if main_package?
  end
end

# == Schema Information
#
# Table name: packages
#
#  id                  :bigint           not null, primary key
#  appstream           :boolean          default(FALSE)
#  architectures       :string
#  build_time          :string
#  description         :text
#  license             :string
#  location            :string
#  name                :string
#  release             :string
#  repository_revision :string
#  size_installed      :string
#  size_package        :string
#  source_rpm          :string
#  summary             :string
#  title               :string
#  url                 :string
#  version             :string
#  weight              :integer          default(100)
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#  repository_id       :bigint
#
# Indexes
#
#  index_packages_on_repository_id  (repository_id)
#
