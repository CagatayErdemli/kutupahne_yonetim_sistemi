class AuthorsController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]
  before_action :set_author, only: [:show]

  def index
    @authors = Author.by_book_count
                     .page(params[:page])
                     .per(12)

    # Arama
    if params[:search].present?
      @authors = @authors.where('name ILIKE ?', "%#{params[:search]}%")
    end
  end

  def show
    @books = @author.books
                    .includes(:category)
                    .order(publication_year: :desc)
                    .page(params[:page])
                    .per(12)

    @reviews = @author.reviews
                      .includes(:user, :book)
                      .order(created_at: :desc)
                      .limit(5)
  end

  private

  def set_author
    @author = Author.find(params[:id])
  end
end