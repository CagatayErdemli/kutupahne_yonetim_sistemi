class ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :check_admin_or_librarian

  def user_loans
    @user = User.find(params[:user_id])
    @loans = @user.loans.includes(:book).order(created_at: :desc)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "kullanici_odunc_gecmisi_#{@user.id}",
               template: 'reports/user_loans',
               layout: 'pdf',
               page_size: 'A4',
               margin: { top: 10, bottom: 10, left: 10, right: 10 },
               show_as_html: params[:debug].present?
      end
    end
  end

  def book_status
    @books = Book.includes(:author, :category).order(:title)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "kitap_durum_raporu_#{Date.today}",
               template: 'reports/book_status',
               layout: 'pdf',
               page_size: 'A4',
               orientation: 'Landscape',
               margin: { top: 10, bottom: 10, left: 10, right: 10 },
               show_as_html: params[:debug].present?
      end
    end
  end

  def overdue_loans
    @overdue_loans = Loan.includes(:user, :book)
                         .where('due_date < ? AND status IN (?)', Date.today, ['active', 'overdue'])
                         .order(due_date: :asc)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "gecikme_raporu_#{Date.today}",
               template: 'reports/overdue_loans',
               layout: 'pdf',
               page_size: 'A4',
               margin: { top: 10, bottom: 10, left: 10, right: 10 },
               show_as_html: params[:debug].present?
      end
    end
  end

  def stats
    @total_books = Book.count
    @total_users = User.count
    @active_loans = Loan.active.count
    @overdue_loans = Loan.overdue.count
    @total_reviews = Review.count
    @avg_rating = Review.average(:rating)&.round(2)
    
    @most_borrowed_books = Book.joins(:loans)
                               .select('books.*, COUNT(loans.id) as loan_count')
                               .group('books.id')
                               .order('loan_count DESC')
                               .limit(10)
    
    @users_with_penalties = User.where('penalty_points > 0')
                                .order(penalty_points: :desc)
                                .limit(10)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "istatistik_raporu_#{Date.today}",
               template: 'reports/stats',
               layout: 'pdf',
               page_size: 'A4',
               margin: { top: 10, bottom: 10, left: 10, right: 10 },
               show_as_html: params[:debug].present?
      end
    end
  end

  private

  def check_admin_or_librarian
    unless current_user.admin? || current_user.librarian?
      redirect_to root_path, alert: 'Bu sayfaya erişim yetkiniz yok.'
    end
  end
end