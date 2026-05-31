require "test_helper"

class MonitorCheckServiceTest < ActiveSupport::TestCase
  ResponseConnection = Struct.new(:response) do
    def run_request(*)
      response
    end
  end

  ErrorConnection = Struct.new(:error) do
    def run_request(*)
      raise error
    end
  end

  test "records a successful check and marks the monitor up" do
    monitor = monitors(:house_royale_api)
    response = Struct.new(:status).new(200)
    connection = ResponseConnection.new(response)

    with_faraday_connection(connection) do
      check_result = MonitorCheckService.new(monitor).call

      assert_equal "success", check_result.status
      assert_equal 200, check_result.status_code
      assert check_result.response_time_ms.present?
      assert_equal "up", monitor.reload.status
      assert monitor.last_checked_at.present?
      assert monitor.last_success_at.present?
    end
  end

  test "records a failure when the status code does not match" do
    monitor = monitors(:house_royale_api)
    response = Struct.new(:status).new(503)
    connection = ResponseConnection.new(response)

    with_faraday_connection(connection) do
      check_result = MonitorCheckService.new(monitor).call

      assert_equal "failure", check_result.status
      assert_equal 503, check_result.status_code
      assert_equal "down", monitor.reload.status
      assert monitor.last_failure_at.present?
    end
  end

  test "records a timeout failure" do
    monitor = monitors(:house_royale_api)
    timeout_error = Faraday::TimeoutError.new("execution expired")
    connection = ErrorConnection.new(timeout_error)

    with_faraday_connection(connection) do
      check_result = MonitorCheckService.new(monitor).call

      assert_equal "timeout", check_result.status
      assert_equal "execution expired", check_result.error_message
      assert_equal "down", monitor.reload.status
      assert monitor.last_checked_at.present?
      assert monitor.last_failure_at.present?
    end
  end

  test "records a connection failure" do
    monitor = monitors(:house_royale_api)
    connection_error = Faraday::ConnectionFailed.new("connection failed")
    connection = ErrorConnection.new(connection_error)

    with_faraday_connection(connection) do
      check_result = MonitorCheckService.new(monitor).call

      assert_equal "connection_error", check_result.status
      assert_equal "connection failed", check_result.error_message
      assert_equal "down", monitor.reload.status
      assert monitor.last_checked_at.present?
      assert monitor.last_failure_at.present?
    end
  end
end
