class MonitorCheckService
  def initialize(monitor)
    @monitor = monitor
  end

  def call
    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    response = connection.run_request(@monitor[:method].downcase.to_sym, @monitor.url, nil, nil)
    response_time_ms = elapsed_time_ms(started_at)
    checked_at = Time.current

    persist_result!(
      status: response.status == @monitor.expected_status ? "success" : "failure",
      status_code: response.status,
      response_time_ms: response_time_ms,
      checked_at: checked_at
    )
  rescue Faraday::TimeoutError => e
    persist_result!(status: "timeout", error_message: e.message, checked_at: Time.current)
  rescue Faraday::ConnectionFailed => e
    persist_result!(status: "connection_error", error_message: e.message, checked_at: Time.current)
  end

  private

  def connection
    @connection ||= Faraday.new do |faraday|
      faraday.options.timeout = @monitor.timeout_seconds
      faraday.options.open_timeout = @monitor.timeout_seconds
    end
  end

  def elapsed_time_ms(started_at)
    ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started_at) * 1000).round
  end

  def persist_result!(attributes)
    EndpointMonitor.transaction do
      check_result = @monitor.check_results.create!(attributes)
      @monitor.update!(monitor_attributes_for(check_result))
      check_result
    end
  end

  def monitor_attributes_for(check_result)
    attributes = {
      status: check_result.success? ? "up" : "down",
      last_checked_at: check_result.checked_at
    }

    if check_result.success?
      attributes[:last_success_at] = check_result.checked_at
    else
      attributes[:last_failure_at] = check_result.checked_at
    end

    attributes
  end
end
