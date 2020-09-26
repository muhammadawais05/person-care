require 'test_helper'

class MailboxControllerTest < ActionController::TestCase
  test "should get inbox" do
    get :inbox
    assert_response :success
  end

  test "should get abuse" do
    get :abuse
    assert_response :success
  end

end
