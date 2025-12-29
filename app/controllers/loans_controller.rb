class LoansController < ApplicationController
  before_action :set_loan, only: [:show, :return_book]

  def index
    @loans = if current_user.admin? || current_user.librarian?
               Loan.includes(:user, :book).order(created_at: :desc)
             else
               current_user.loans.includes(:book)
             end

    @loans = @loans.page(params[:page]).per(20)

    # Filtreleme
    if params[:status].present?
      @loans = @loans.where(status: params[:status])
    end
  end

  def show
  end

  def my_loans
    @loans = current_user.loans
                         .includes(:book)
                         .order(created_at: :desc)
                         .page(params[:page])
                         .per(10)
  end

  def overdue
    @loans = if current_user.admin? || current_user.librarian?
               Loan.overdue.includes(:user, :book)
             else
               current_user.loans.overdue.includes(:book)
             end

    @loans = @loans.page(params[:page]).per(20)
  end

  def return_book
    if @loan.user == current_user || current_user.librarian? || current_user.admin?
      if @loan.mark_as_returned
        # Gecikme varsa ceza puanı ekle
        if @loan.days_overdue > 0
          penalty = @loan.days_overdue * 2
          @loan.user.increment!(:penalty_points, penalty)
          redirect_to @loan, notice: "Kitap iade edildi. #{@loan.days_overdue} gün gecikme nedeniyle #{penalty} ceza puanı eklendi."
        else
          redirect_to @loan, notice: 'Kitap başarıyla iade edildi.'
        end
      else
        redirect_to @loan, alert: 'Kitap iade edilirken hata oluştu.'
      end
    else
      redirect_to loans_path, alert: 'Bu işlem için yetkiniz yok.'
    end
  end

  private

  def set_loan
    @loan = Loan.find(params[:id])
  end
end