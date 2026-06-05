class MonitorCheckService
  def initialize(monitor)
    @monitor = monitor
  end

  def call
    previous_status = @monitor.status
    started_at = Process.clock_gettime(Process::CLOCK_MONOTONIC)

    http_method = @monitor[:method].downcase.to_sym
    body = method_supports_body?(http_method) ? @monitor.request_body : nil
    headers = parse_headers(@monitor.request_headers)

    response = connection.run_request(http_method, @monitor.url, body, headers)
    response_time_ms = elapsed_time_ms(started_at)

    persist_result!(
      previous_status: previous_status,
      status: response.status == @monitor.expected_status ? "success" : "failure",
      status_code: response.status,
      response_time_ms: response_time_ms,
      checked_at: Time.current
    )
  rescue Faraday::TimeoutError => e
    persist_result!(previous_status: @monitor.status, status: "timeout", error_message: e.message, checked_at: Time.current)
  rescue Faraday::ConnectionFailed => e
    persist_result!(previous_status: @monitor.status, status: "connection_error", error_message: e.message, checked_at: Time.current)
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

  def method_supports_body?(http_method)
    %i[post put patch].include?(http_method)
  end

  def parse_headers(headers)
    return {} if headers.blank?
    headers.is_a?(Hash) ? headers : JSON.parse(headers)
  rescue JSON::ParserError
    {}
  end

  def persist_result!(previous_status:, **attributes)
    EndpointMonitor.transaction do
      check_result = @monitor.check_results.create!(attributes)
      monitor_attrs = monitor_attributes_for(check_result)
      @monitor.update!(monitor_attrs)

      handle_incident(previous_status, monitor_attrs[:status])
      handle_alert(previous_status, monitor_attrs[:status])

      check_result
    end
  end

  def monitor_attributes_for(check_result)
    attrs = {
      status: check_result.success? ? "up" : "down",
      last_checked_at: check_result.checked_at
    }
    attrs[:last_success_at] = check_result.checked_at if check_result.success?
    attrs[:last_failure_at] = check_result.checked_at unless check_result.success?
    attrs
  end

  def handle_incident(previous_status, new_status)
    if previous_status != "down" && new_status == "down"
      @monitor.incidents.create!(started_at: Time.current)
    elsif previous_status == "down" && new_status == "up"
      open_incident = @monitor.incidents.open.order(started_at: :desc).first
      if open_incident
        resolved_at = Time.current
        open_incident.update!(
          resolved_at: resolved_at,
          duration_seconds: (resolved_at - open_incident.started_at).to_i
        )
      end
    end
  end

  def handle_alert(previous_status, new_status)
    return unless @monitor.alert_on_failure?

    if previous_status != "down" && new_status == "down"
      MonitorAlertJob.perform_later(@monitor.id, "up_to_down")
    elsif previous_status == "down" && new_status == "up"
      MonitorAlertJob.perform_later(@monitor.id, "down_to_up")
    end
  end
end
