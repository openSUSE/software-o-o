# frozen_string_literal: true

class SearchController < ApplicationController
  before_action :set_distribution

  def index
    @cards = @distribution.packages.where(appstream: true).where('name ILIKE ?',
                                                                 "%#{params[:q]}%").order('LENGTH(name) ASC').order(:weight)
    @packages = @distribution.packages.where(appstream: false).where('name ILIKE ?',
                                                                     "%#{params[:q]}%").order('LENGTH(name) ASC').order(:weight)
  end
end
