namespace :scheduler do
  desc "Check for overdue loans and apply penalties"
  task check_overdue_loans: :environment do
    puts "Checking overdue loans..."
    OverdueCheckerWorker.perform_async
    puts "Overdue checker job queued."
  end
end