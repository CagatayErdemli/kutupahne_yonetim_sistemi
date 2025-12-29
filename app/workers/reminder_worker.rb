class ReminderWorker
  include Sidekiq::Worker
  
  sidekiq_options queue: 'default', retry: 3

  def perform(loan_id)
    loan = Loan.find_by(id: loan_id)
    return unless loan && loan.active?

    days_until_due = (loan.due_date - Date.today).to_i

    # İade tarihine 3 gün kala hatırlatma gönder
    if days_until_due <= 3 && days_until_due > 0
      LoanMailer.due_date_reminder(loan).deliver_now
      Rails.logger.info "Reminder email sent for loan ##{loan.id}"
    end
  end
end