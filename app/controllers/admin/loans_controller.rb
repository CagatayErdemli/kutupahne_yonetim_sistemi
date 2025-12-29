class Admin::LoansController < ApplicationController
  before_action :require_librarian_or_admin!
  before_action :set_loan, only: [:show, :mark_returned]

  def index
    @loans = Loan.includes(:user, :book)
                 .order(created_at: :desc)
                 .page(params[:page])
                 .per(20)

    # Filtreleme
    if params[:status].present?
      @loans = @loans.where(status: params[:status])
    end

    if params[:user_id].present?
      @loans = @loans.where(user_id: params[:user_id])
    end
  end

  def show
  end

  def mark_returned
    if @loan.mark_as_returned
      # Gecikme kontrolü ve ceza puanı
      if @loan.days_overdue > 0
        penalty = @loan.days_overdue * 2
        @loan.user.increment!(:penalty_points, penalty)
        redirect_to admin_loan_path(@loan), 
                    notice: "Kitap iade edildi. #{@loan.days_overdue} gün gecikme için #{penalty} ceza puanı eklendi."
      else
        redirect_to admin_loan_path(@loan), notice: 'Kitap başarıyla iade edildi.'
      end
    else
      redirect_to admin_loan_path(@loan), alert: 'İade işlemi başarısız.'
    end
  end

  private

  def set_loan
    @loan = Loan.find(params[:id])
  end
end