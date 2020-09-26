class LibrariesController < ApplicationController
  use_growlyflash
  before_action :set_library, only: [:show, :edit, :update, :destroy]

  respond_to :html

  def index
    @libraries = Library.all.order("created_at DESC")
    @library = Library.new
    # respond_with(@libraries)
  end

  def show
    respond_with(@library)
  end

  def new
    @library = Library.new
    respond_with(@library)
  end

  def edit
    respond_to do |format|
      format.js
    end
  end

  def create
    @library = Library.new(library_params)
    @library.uploaded_by = current_user.id
    if !params[:library][:link_url].blank? && !params[:library][:link_url].include?("http://")
      @library.link_url = "http://#{params[:library][:link_url]}" if !params[:library][:link_url].include?("https://")
    end
    if @library.save
      flash[:success] = "Library created successfully &nbsp;"
    else
      if @library.errors[:item_content_type].blank?
        flash[:alert] = "#{@library.errors.full_messages.first.to_s} &nbsp;"
      else
        flash[:alert] = "#{@library.errors[:item_content_type].first.to_s} &nbsp;"
      end
    end
    respond_to do |format|
      format.js
      format.html {redirect_to libraries_path}
    end
  end

  def update
    if !params[:library][:link_url].blank? && !params[:library][:link_url].include?("http://")
      params[:library][:link_url] = "http://#{params[:library][:link_url]}" if !params[:library][:link_url].include?("https://")
    end
    @library.update(library_params)
    if @library.errors.blank?
      flash[:success] = "Library updated successfully &nbsp;"
    else
      flash[:alert] = "#{@library.errors.full_messages.first.to_s} &nbsp;"
    end
    respond_to do |format|
      format.js
      format.html {redirect_to libraries_path}
    end
  end

  def destroy

    if @library.destroy
      flash[:success] = "Library deleted successfully &nbsp;"
    else
      flash[:error] = "Library cann't be deleted &nbsp;"
    end
    respond_to do |format|
      format.js
    end
  end

  private
    def set_library
      @library = Library.where(id: params[:id]).first
    end

    def library_params
      params.require(:library).permit(:title, :author, :description, :cover, :item, :link_url, :uploaded_by)
    end
end
