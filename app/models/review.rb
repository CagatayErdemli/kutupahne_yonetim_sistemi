# app/models/review.rb
class Review < ApplicationRecord
  
  belongs_to :user
  belongs_to :book

  
  validates :rating, presence: true, 
                     numericality: { only_integer: true, 
                                   greater_than_or_equal_to: 1, 
                                   less_than_or_equal_to: 5 }
  validates :content, presence: true, length: { minimum: 10 }
  validates :user_id, uniqueness: { scope: :book_id, 
                                   message: "Bu kitaba zaten değerlendirme yapmışsınız" }

  # Callbacks
  after_create :update_book_rating
  after_update :update_book_rating
  after_destroy :update_book_rating

  
  scope :recent, -> { where('created_at >= ?', 1.month.ago) }
  scope :high_rated, -> { where('rating >= 4') }

  private

  def update_book_rating
    book.calculate_rating
  end
end