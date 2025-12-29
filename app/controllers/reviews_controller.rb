class ReviewsController < ApplicationController
  before_action :set_book, only: [:create]
  before_action :set_review, only: [:destroy]

  def create
    @review = @book.reviews.build(review_params)
    @review.user = current_user

    if @review.save
      redirect_to @book, notice: 'Değerlendirmeniz başarıyla eklendi.'
    else
      redirect_to @book, alert: @review.errors.full_messages.join(', ')
    end
  end

  def destroy
    if @review.user == current_user || current_user.admin?
      @book = @review.book
      @review.destroy
      redirect_to @book, notice: 'Değerlendirme silindi.'
    else
      redirect_to root_path, alert: 'Bu işlem için yetkiniz yok.'
    end
  end

  private

  def set_book
    @book = Book.find(params[:book_id])
  end

  def set_review
    @review = Review.find(params[:id])
  end

  def review_params
    params.require(:review).permit(:rating, :content)
  end
end