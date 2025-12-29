class LoanMailer < ApplicationMailer
  default from: 'kutuphane@example.com'

  def due_date_reminder(loan)
    @loan = loan
    @user = loan.user
    @book = loan.book
    @days_remaining = (loan.due_date - Date.today).to_i

    mail(
      to: @user.email,
      subject: "Kitap İade Hatırlatması: #{@book.title}"
    )
  end

  def overdue_notification(loan)
    @loan = loan
    @user = loan.user
    @book = loan.book
    @days_overdue = (Date.today - loan.due_date).to_i

    mail(
      to: @user.email,
      subject: "Gecikmiş Kitap: #{@book.title}"
    )
  end
end