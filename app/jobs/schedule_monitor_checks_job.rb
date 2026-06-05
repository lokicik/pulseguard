class ScheduleMonitorChecksJob < ApplicationJob
  queue_as :default

  def perform
    EndpointMonitor.where.not(status: :paused).find_each do |monitor|
      next if monitor.last_checked_at &&
              monitor.last_checked_at > monitor.check_interval_minutes.minutes.ago

      MonitorCheckJob.perform_later(monitor.id)
    end
  end
end
