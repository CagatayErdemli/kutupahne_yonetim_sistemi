class Admin::CategoriesController < ApplicationController
  before_action :require_admin!
  before_action :set_category, only: [:edit, :update, :destroy]

  def index
    @categories = Category.includes(:books)
                          .order(:name)
                          .page(params[:page])
                          .per(15)
  end

  def new
    @category = Category.new
  end

  def create
    @category = Category.new(category_params)
    
    if @category.save
      redirect_to admin_categories_path, notice: 'Kategori başarıyla oluşturuldu.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @category.update(category_params)
      redirect_to admin_categories_path, notice: 'Kategori başarıyla güncellendi.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @category.books.any?
      redirect_to admin_categories_path, alert: 'Kitabı olan kategori silinemez.'
    else
      @category.destroy
      redirect_to admin_categories_path, notice: 'Kategori başarıyla silindi.'
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end

  def category_params
    params.require(:category).permit(:name, :description)
  end
end