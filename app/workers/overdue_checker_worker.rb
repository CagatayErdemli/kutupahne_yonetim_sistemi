class OverdueCheckerWorker
  include Sidekiq::Worker
  
  sidekiq_options queue: 'default', retry: 3

  def perform
    # Süresi geçmiş aktif ödünç kayıtlarını bul
    overdue_loans = Loan.where('due_date < ? AND status = ?', Date.today, 'active')
    
    overdue_loans.find_each do |loan|
      # Status'ü overdue yap
      loan.update(status: :overdue)
      
      # Ceza puanı ekle (günlük 2 puan)
      days_overdue = (Date.today - loan.due_date).to_i
      penalty = days_overdue * 2
      loan.user.increment!(:penalty_points, penalty)
      
      # Bildirim maili gönder
      LoanMailer.overdue_notification(loan).deliver_now
      
      Rails.logger.info "Loan ##{loan.id} marked as overdue. Penalty: #{penalty} points"
    end
    
    Rails.logger.info "Overdue checker completed. #{overdue_loans.count} loans processed."
  end
end