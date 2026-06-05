class MonitorCheckJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(monitor_id)
    monitor = EndpointMonitor.find_by(id: monitor_id)
    return if monitor.nil? || monitor.paused?

    MonitorCheckService.new(monitor).call
  end
end
