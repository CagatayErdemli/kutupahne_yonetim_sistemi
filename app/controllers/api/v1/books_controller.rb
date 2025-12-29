# app/controllers/api/v1/books_controller.rb
class Api::V1::BooksController < Api::V1::BaseController
  skip_before_action :authenticate_api_user!, only: [:index, :show, :available, :search]
  before_action :set_book, only: [:show, :reviews]

  def index
    @books = Book.includes(:author, :category)
                 .order(created_at: :desc)
                 .page(params[:page])
                 .per(params[:per_page] || 20)

    render json: {
      books: @books.as_json(include: [:author, :category]),
      meta: pagination_meta(@books)
    }
  end

  def show
    render json: @book.as_json(
      include: {
        author: { only: [:id, :name] },
        category: { only: [:id, :name] },
        reviews: { 
          include: { user: { only: [:id, :name] } },
          methods: [:created_at]
        }
      },
      methods: [:available_for_loan?]
    )
  end

  def available
    @books = Book.available
                 .includes(:author, :category)
                 .order(title: :asc)
                 .page(params[:page])
                 .per(params[:per_page] || 20)

    render json: {
      books: @books.as_json(include: [:author, :category]),
      meta: pagination_meta(@books)
    }
  end

  def search
    query = params[:q]
    
    if query.blank?
      render json: { error: 'Search query is required' }, status: :bad_request
      return
    end

    @books = Book.includes(:author, :category)
                 .where('title ILIKE ? OR description ILIKE ?', "%#{query}%", "%#{query}%")
                 .or(Book.includes(:author, :category).where(authors: { name: query }))
                 .order(title: :asc)
                 .page(params[:page])
                 .per(params[:per_page] || 20)

    render json: {
      books: @books.as_json(include: [:author, :category]),
      meta: pagination_meta(@books),
      query: query
    }
  end

  def reviews
    @reviews = @book.reviews
                    .includes(:user)
                    .order(created_at: :desc)
                    .page(params[:page])
                    .per(params[:per_page] || 10)

    render json: {
      reviews: @reviews.as_json(include: { user: { only: [:id, :name] } }),
      meta: pagination_meta(@reviews),
      book: @book.as_json(only: [:id, :title, :rating])
    }
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def pagination_meta(collection)
    {
      current_page: collection.current_page,
      next_page: collection.next_page,
      prev_page: collection.prev_page,
      total_pages: collection.total_pages,
      total_count: collection.total_count
    }
  end
end