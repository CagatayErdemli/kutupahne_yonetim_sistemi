class Loan < ApplicationRecord
  
  enum status: { active: 0, completed: 1, overdue: 2 }

  
  belongs_to :user
  belongs_to :book

  
  validates :due_date, presence: true
  validate :due_date_must_be_future, on: :create
  validate :user_can_borrow, on: :create
  validate :book_available, on: :create

  # Callbacks
  before_create :set_due_date
  after_create :decrease_book_stock
  after_create :schedule_reminder
  after_update :handle_return, if: :saved_change_to_status?

  
  scope :active, -> { where(status: :active) }
  scope :overdue, -> { where(status: :overdue) }
  scope :recent, -> { where('created_at >= ?', 1.month.ago) }

  
  def mark_as_returned
    update!(status: :completed, return_date: Date.current)
  end

  def mark_as_overdue
    update!(status: :overdue) if active? && Date.current > due_date
  end

  def days_overdue
    return 0 unless overdue? || (active? && Date.current > due_date)
    (Date.current - due_date).to_i
  end

  private

  def set_due_date
    self.due_date ||= 2.weeks.from_now.to_date
  end

  def due_date_must_be_future
    if due_date.present? && due_date <= Date.current
      errors.add(:due_date, "gelecek bir tarih olmalıdır")
    end
  end

  def user_can_borrow
    unless user.can_borrow?
      if user.penalty_points >= 30
        errors.add(:base, "Ceza puanınız 30 ve üzerinde olduğu için ödünç alamazsınız")
      elsif user.active_loans_count >= 3
        errors.add(:base, "Maksimum 3 aktif ödünç alma hakkınız var")
      end
    end
  end

  def book_available
    unless book.available_for_loan?
      errors.add(:base, "Bu kitap şu anda stokta bulunmamaktadır")
    end
  end

  def decrease_book_stock
    book.decrease_stock!
  end

  def handle_return
    if completed?
      book.increase_stock!
      self.return_date = Date.current
      save
    end
  end

  def schedule_reminder
    # 3 gün önceden hatırlatma için job schedule et
    reminder_date = due_date - 3.days
    delay = (reminder_date.to_time - Time.current).to_i
    
    if delay > 0
      ReminderWorker.perform_in(delay.seconds, id)
      Rails.logger.info "Reminder scheduled for loan ##{id} at #{reminder_date}"
    end
  end
end