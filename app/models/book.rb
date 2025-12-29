# app/models/book.rb
class Book < ApplicationRecord
  
  enum status: { available: 0, low_stock: 1 }

  
  belongs_to :category
  belongs_to :author
  has_many :loans, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :borrowers, through: :loans, source: :user

  
  validates :title, presence: true
  validates :stock_count, numericality: { greater_than_or_equal_to: 0 }
  validates :author, presence: true

  
  before_save :update_stock_status
  after_commit :calculate_rating, if: -> { saved_change_to_id? || reviews.any? }

  
  scope :available, -> { where('stock_count > 0') }
  scope :highly_rated, -> { where('rating >= 4.0') }

  
  def available_for_loan?
    stock_count > 0
  end

  def decrease_stock!
    update!(stock_count: stock_count - 1)
  end

  def increase_stock!
    update!(stock_count: stock_count + 1)
  end

  def calculate_rating
    return if reviews.empty?
    
    avg_rating = reviews.average(:rating).to_f.round(2)
    update_column(:rating, avg_rating)
  end

  private

  def update_stock_status
    self.status = stock_count < 3 ? :low_stock : :available
  end
end