require "test_helper"

class LoansControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get loans_index_url
    assert_response :success
  end

  test "should get show" do
    get loans_show_url
    assert_response :success
  end

  test "should get my_loans" do
    get loans_my_loans_url
    assert_response :success
  end

  test "should get overdue" do
    get loans_overdue_url
    assert_response :success
  end

  test "should get return_book" do
    get loans_return_book_url
    assert_response :success
  end
end
