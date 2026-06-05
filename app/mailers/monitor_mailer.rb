class MonitorMailer < ApplicationMailer
  def alert_down(monitor)
    @monitor = monitor
    @project = monitor.project
    @user = @project.user
    mail(
      to: @user.email,
      subject: "[PulseGuard] #{@monitor.name} is DOWN"
    )
  end

  def alert_up(monitor)
    @monitor = monitor
    @project = monitor.project
    @user = @project.user
    mail(
      to: @user.email,
      subject: "[PulseGuard] #{@monitor.name} has recovered"
    )
  end
end
