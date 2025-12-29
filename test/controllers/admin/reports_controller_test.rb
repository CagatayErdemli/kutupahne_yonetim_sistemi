require "test_helper"

class Admin::ReportsControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get admin_reports_index_url
    assert_response :success
  end

  test "should get user_history" do
    get admin_reports_user_history_url
    assert_response :success
  end

  test "should get book_status" do
    get admin_reports_book_status_url
    assert_response :success
  end

  test "should get overdue_report" do
    get admin_reports_overdue_report_url
    assert_response :success
  end
end
