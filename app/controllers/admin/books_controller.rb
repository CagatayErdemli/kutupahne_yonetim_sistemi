# app/controllers/admin/books_controller.rb
class Admin::BooksController < ApplicationController
  before_action :require_librarian_or_admin!
  before_action :set_book, only: [:edit, :update, :destroy]

  def index
    @books = Book.includes(:author, :category)
                 .order(created_at: :desc)
                 .page(params[:page])
                 .per(20)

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

  def new
    @book = Book.new
    @categories = Category.all
    @authors = Author.all
  end

  def create
    @book = Book.new(book_params)
    
    if @book.save
      redirect_to admin_books_path, notice: 'Kitap başarıyla oluşturuldu.'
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
      redirect_to admin_books_path, notice: 'Kitap başarıyla güncellendi.'
    else
      @categories = Category.all
      @authors = Author.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @book.loans.active.any?
      redirect_to admin_books_path, alert: 'Aktif ödünç alınmış kitap silinemez.'
    else
      @book.destroy
      redirect_to admin_books_path, notice: 'Kitap başarıyla silindi.'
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