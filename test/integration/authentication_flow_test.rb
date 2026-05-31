require "test_helper"

class AuthenticationFlowTest < ActionDispatch::IntegrationTest
  test "user can sign up, log out, and log back in" do
    get sign_up_path
    assert_response :success

    post sign_up_path, params: {
      user: {
        email: "newuser@example.com",
        password: "password123",
        password_confirmation: "password123"
      }
    }

    assert_redirected_to dashboard_path
    follow_redirect!
    assert_response :success
    assert_includes response.body, "Dashboard"

    delete logout_path
    assert_redirected_to login_path

    post login_path, params: { email: "newuser@example.com", password: "password123" }
    assert_redirected_to dashboard_path
  end
end
