# app/controllers/api/v1/loans_controller.rb
class Api::V1::LoansController < Api::V1::BaseController
  before_action :set_loan, only: [:return]

  def create
    book = Book.find(params[:book_id])
    @loan = Loan.new(user: current_user, book: book)

    if @loan.save
      render json: {
        message: 'Kitap başarıyla ödünç alındı',
        loan: @loan.as_json(include: { book: { only: [:id, :title] } })
      }, status: :created
    else
      render json: { 
        errors: @loan.errors.full_messages 
      }, status: :unprocessable_entity
    end
  end

  def return
    if @loan.user != current_user
      render json: { error: 'Unauthorized' }, status: :unauthorized
      return
    end

    if @loan.mark_as_returned
      penalty = 0
      if @loan.days_overdue > 0
        penalty = @loan.days_overdue * 2
        @loan.user.increment!(:penalty_points, penalty)
      end

      render json: {
        message: 'Kitap başarıyla iade edildi',
        loan: @loan.as_json(include: { book: { only: [:id, :title] } }),
        penalty_added: penalty,
        days_overdue: @loan.days_overdue
      }
    else
      render json: { error: 'İade işlemi başarısız' }, status: :unprocessable_entity
    end
  end

  def overdue
    @loans = if current_user.admin? || current_user.librarian?
               Loan.overdue.includes(:user, :book)
             else
               current_user.loans.overdue.includes(:book)
             end

    @loans = @loans.page(params[:page]).per(params[:per_page] || 20)

    render json: {
      loans: @loans.as_json(
        include: {
          user: { only: [:id, :name, :email] },
          book: { only: [:id, :title] }
        },
        methods: [:days_overdue]
      ),
      meta: pagination_meta(@loans)
    }
  end

  private

  def set_loan
    @loan = Loan.find(params[:id])
  end

  def pagination_meta(collection)
    {
      current_page: collection.current_page,
      next_page: collection.next_page,
      prev_page: collection.prev_page,
      total_pages: collection.total_pages,
      total_count: collection.total_count
    }
  end
end