class CategoriesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]
  before_action :set_category, only: [:show]

  def index
    @categories = Category.includes(:books)
                          .order(:name)
                          .page(params[:page])
                          .per(12)
  end

  def show
    @books = @category.books
                      .includes(:author)
                      .order(created_at: :desc)
                      .page(params[:page])
                      .per(12)

    # Filtreleme
    if params[:status].present?
      @books = @books.where(status: params[:status])
    end

    if params[:rating].present?
      @books = @books.where('rating >= ?', params[:rating].to_f)
    end
  end

  private

  def set_category
    @category = Category.find(params[:id])
  end
end