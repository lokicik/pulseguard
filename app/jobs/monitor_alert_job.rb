class MonitorAlertJob < ApplicationJob
  queue_as :default

  discard_on ActiveJob::DeserializationError

  def perform(monitor_id, transition)
    monitor = EndpointMonitor.find_by(id: monitor_id)
    return unless monitor&.alert_on_failure?

    case transition
    when "up_to_down"
      MonitorMailer.alert_down(monitor).deliver_now
    when "down_to_up"
      MonitorMailer.alert_up(monitor).deliver_now
    end
  end
end
