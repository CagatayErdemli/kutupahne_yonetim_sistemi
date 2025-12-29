# app/models/author.rb
class Author < ApplicationRecord
  
  has_many :books, dependent: :destroy
  has_many :reviews, through: :books

  
  validates :name, presence: true

  
  scope :by_book_count, -> { 
    left_joins(:books)
      .group(:id)
      .order('COUNT(books.id) DESC') 
  }
end