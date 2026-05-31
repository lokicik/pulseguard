require "test_helper"

class ManualCheckFlowTest < ActionDispatch::IntegrationTest
  ResponseConnection = Struct.new(:response) do
    def run_request(*)
      response
    end
  end

  test "user creates a project, adds a monitor, runs a check, and sees the stored result" do
    sign_in_as(users(:lokman))

    post projects_path, params: {
      project: {
        name: "PulseGuard Launch",
        description: "First milestone project"
      }
    }
    project = Project.order(:created_at).last

    post project_monitors_path(project), params: {
      monitor: {
        name: "Marketing site",
        url: "https://example.com/health",
        method: "GET",
        expected_status: 200,
        timeout_seconds: 5
      }
    }
    monitor = project.monitors.order(:created_at).last

    response_object = Struct.new(:status).new(200)
    connection = ResponseConnection.new(response_object)

    with_faraday_connection(connection) do
      post run_check_project_monitor_path(project, monitor)
    end

    assert_redirected_to project_monitor_path(project, monitor)

    follow_redirect!
    assert_response :success
    monitor.reload
    check_result = monitor.check_results.first

    assert_equal "up", monitor.status
    assert_equal "success", check_result.status
    assert check_result.response_time_ms.present?
    assert_includes response.body, "Check completed successfully."
    assert_includes response.body, check_result.response_time_ms.to_s
  end
end
