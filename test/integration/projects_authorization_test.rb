require "test_helper"

class ProjectsAuthorizationTest < ActionDispatch::IntegrationTest
  test "requires authentication for projects" do
    get projects_path

    assert_redirected_to login_path
  end

  test "cannot access another users project" do
    sign_in_as(users(:lokman))

    get project_path(projects(:outsider_project))

    assert_response :not_found
  end
end
