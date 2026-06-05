class StatusPagesController < ApplicationController
  layout "status_page"

  def show
    @project = Project.find_by!(public_token: params[:token])
    @monitors = @project.monitors.where.not(status: :paused).order(:name)
  end
end
