require "test_helper"

class MonitorsAuthorizationTest < ActionDispatch::IntegrationTest
  test "cannot access another users monitor" do
    sign_in_as(users(:lokman))

    get project_monitor_path(projects(:outsider_project), monitors(:outsider_api))

    assert_response :not_found
  end
end
