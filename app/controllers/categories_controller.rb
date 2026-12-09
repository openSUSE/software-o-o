# frozen_string_literal: true

class CategoriesController < ApplicationController
  before_action :set_distribution
  before_action :set_category, only: %i[show]

  def show
    @cards = @category.packages.with_screenshots.where(appstream: true).where(repository: [@distribution.repositories]).order(:name)
    @packages = @category.packages.without_screenshots.where(appstream: true).where(repository: [@distribution.repositories]).order(:name)
    @related_categories = @category.related
  end

  private

  def set_category
    @category = @distribution.categories.find_by!(name: params[:name])
  end
end
