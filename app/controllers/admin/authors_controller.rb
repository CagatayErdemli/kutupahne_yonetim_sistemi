# app/controllers/admin/authors_controller.rb
class Admin::AuthorsController < ApplicationController
  before_action :require_admin!
  before_action :set_author, only: [:edit, :update, :destroy]

  def index
    @authors = Author.by_book_count
                     .page(params[:page])
                     .per(15)

    if params[:search].present?
      @authors = @authors.where('name ILIKE ?', "%#{params[:search]}%")
    end
  end

  def new
    @author = Author.new
  end

  def create
    @author = Author.new(author_params)
    
    if @author.save
      redirect_to admin_authors_path, notice: 'Yazar başarıyla oluşturuldu.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @author.update(author_params)
      redirect_to admin_authors_path, notice: 'Yazar başarıyla güncellendi.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @author.books.any?
      redirect_to admin_authors_path, alert: 'Kitabı olan yazar silinemez.'
    else
      @author.destroy
      redirect_to admin_authors_path, notice: 'Yazar başarıyla silindi.'
    end
  end

  private

  def set_author
    @author = Author.find(params[:id])
  end

  def author_params
    params.require(:author).permit(:name, :biography)
  end
end