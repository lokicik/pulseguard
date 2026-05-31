class MonitorsController < ApplicationController
  before_action :require_authentication
  before_action :set_project
  before_action :set_monitor, only: %i[show edit update destroy run_check]

  def index
    redirect_to @project
  end

  def show
    @recent_check_results = @monitor.check_results.recent.limit(10)
    @latest_check_result = @recent_check_results.first
  end

  def new
    @monitor = @project.monitors.new(method: "GET", expected_status: 200, timeout_seconds: 5)
  end

  def create
    @monitor = @project.monitors.new(monitor_params)

    if @monitor.save
      redirect_to project_monitor_path(@project, @monitor), notice: "Monitor created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @monitor.update(monitor_params)
      redirect_to project_monitor_path(@project, @monitor), notice: "Monitor updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @monitor.destroy
    redirect_to @project, notice: "Monitor deleted."
  end

  def run_check
    check_result = MonitorCheckService.new(@monitor).call
    flash_key = check_result.success? ? :notice : :alert
    flash[flash_key] = check_result.success? ? "Check completed successfully." : "Check completed with a failure."
    redirect_to project_monitor_path(@project, @monitor)
  end

  private

  def set_project
    @project = current_user.projects.find(params[:project_id])
  end

  def set_monitor
    @monitor = @project.monitors.find(params[:id])
  end

  def monitor_params
    params.require(:monitor).permit(:name, :url, :method, :expected_status, :timeout_seconds)
  end
end
