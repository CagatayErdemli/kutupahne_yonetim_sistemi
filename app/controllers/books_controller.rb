class BooksController < ApplicationController
  before_action :set_book, only: [:show, :edit, :update, :destroy, :borrow]
  before_action :require_librarian_or_admin!, except: [:index, :show, :borrow]
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @books = Book.includes(:author, :category)
                 .order(created_at: :desc)
                 .page(params[:page])
                 .per(12)

    # Filtreleme
    if params[:category_id].present?
      @books = @books.where(category_id: params[:category_id])
    end

    if params[:status].present?
      @books = @books.where(status: params[:status])
    end

    if params[:search].present?
      @books = @books.where('title ILIKE ?', "%#{params[:search]}%")
    end

    @categories = Category.all
  end

  def show
    @reviews = @book.reviews.includes(:user).order(created_at: :desc)
    @review = Review.new if user_signed_in?
  end

  def new
    @book = Book.new
    @categories = Category.all
    @authors = Author.all
  end

  def create
    @book = Book.new(book_params)
    
    if @book.save
      redirect_to @book, notice: 'Kitap başarıyla oluşturuldu.'
    else
      @categories = Category.all
      @authors = Author.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @categories = Category.all
    @authors = Author.all
  end

  def update
    if @book.update(book_params)
      redirect_to @book, notice: 'Kitap başarıyla güncellendi.'
    else
      @categories = Category.all
      @authors = Author.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @book.destroy
    redirect_to books_url, notice: 'Kitap başarıyla silindi.'
  end

  def borrow
    @loan = Loan.new(user: current_user, book: @book)
    
    if @loan.save
      redirect_to @book, notice: 'Kitap başarıyla ödünç alındı.'
    else
      redirect_to @book, alert: @loan.errors.full_messages.join(', ')
    end
  end

  private

  def set_book
    @book = Book.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :description, :publication_year, 
                                  :stock_count, :category_id, :author_id)
  end
end