module LoansHelper
  def loan_status_class(loan)
    case loan.status
    when 'active'
      'bg-blue-100 text-blue-800'
    when 'completed'
      'bg-green-100 text-green-800'
    when 'overdue'
      'bg-red-100 text-red-800'
    end
  end
end