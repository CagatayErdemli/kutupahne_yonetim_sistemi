class Admin::ReportsController < ApplicationController
  before_action :require_librarian_or_admin!

  def index
    # Rapor seçim sayfası
  end

  def user_history
    if params[:user_id].present?
      @user = User.find(params[:user_id])
      @loans = @user.loans.includes(:book).order(created_at: :desc)
      
      respond_to do |format|
        format.html
        format.pdf do
          render pdf: "kullanici_gecmis_#{@user.id}",
                 template: 'admin/reports/user_history_pdf',
                 layout: 'pdf'
        end
      end
    else
      @users = User.order(:name)
    end
  end

  def book_status
    @books = Book.includes(:author, :category)
                 .order(:title)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "kitap_durum_raporu",
               template: 'admin/reports/book_status_pdf',
               layout: 'pdf'
      end
    end
  end

  def overdue_report
    @overdue_loans = Loan.overdue
                         .includes(:user, :book)
                         .order(due_date: :asc)
    
    respond_to do |format|
      format.html
      format.pdf do
        render pdf: "gecikme_raporu",
               template: 'admin/reports/overdue_report_pdf',
               layout: 'pdf'
      end
    end
  end
end