class Admin::DashboardController < ApplicationController
  before_action :require_admin!

  def index
    @stats = {
      total_books: Book.count,
      total_users: User.count,
      active_loans: Loan.active.count,
      overdue_loans: Loan.overdue.count,
      total_categories: Category.count,
      total_authors: Author.count,
      low_stock_books: Book.low_stock.count,
      users_with_penalty: User.with_penalty.count
    }

    @recent_loans = Loan.includes(:user, :book)
                        .order(created_at: :desc)
                        .limit(10)

    @overdue_loans = Loan.overdue
                         .includes(:user, :book)
                         .order(due_date: :asc)
                         .limit(10)

    @low_stock_books = Book.low_stock
                           .includes(:author)
                           .order(stock_count: :asc)
                           .limit(10)
  end
end