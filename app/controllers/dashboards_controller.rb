class DashboardsController < ApplicationController
  before_action :require_authentication

  def show
    @projects = current_user.projects.includes(:monitors).order(:name)
    @monitors = current_user.monitors.includes(:project).order(:name)
    @recent_check_results = current_user.check_results.includes(monitor: :project).recent.limit(10)
    @average_response_time_ms = current_user.check_results.where.not(response_time_ms: nil).average(:response_time_ms)&.round
  end
end
