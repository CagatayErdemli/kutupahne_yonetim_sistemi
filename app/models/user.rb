class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable



  enum :role,{ member: 0, librarian: 1, admin: 2 }


  has_many :loans, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :borrowed_books, through: :loans, source: :book

  validates :name, presence: true
  validates :penalty_points, numericality: { greater_than_or_equal_to: 0 }
  validate :max_active_loans_limit
  validate :penalty_check_for_borrowing

  scope :active_borrowers, -> { joins(:loans).where(loans: { status: :active }).distinct }
  scope :with_penalty, -> { where('penalty_points > 0') }


  def active_loans_count
    loans.active.count
  end

  def can_borrow?
    penalty_points < 30 && active_loans_count < 3
  end

  private

  def max_active_loans_limit
    if active_loans_count >= 3
      errors.add(:base, 'Maximum 3 aktif ödünç alma hakkınız var')
    end
  end

  def penalty_check_for_borrowing
    if penalty_points >= 30
      errors.add(:base, 'Ceza puanınız 30 ve üzerinde olduğu için ödünç alamazsınız')
    end
  end
end
