class ProjectsController < ApplicationController
  before_action :require_authentication
  before_action :set_project, only: %i[show edit update destroy]

  def index
    @projects = current_user.projects.includes(:monitors).order(:name)
  end

  def show
    @monitors = @project.monitors.includes(:check_results).order(:name)
    @recent_check_results = @project.check_results.includes(:monitor).recent.limit(10)
  end

  def new
    @project = current_user.projects.new
  end

  def create
    @project = current_user.projects.new(project_params)

    if @project.save
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @project.update(project_params)
      redirect_to @project, notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @project.destroy
    redirect_to projects_path, notice: "Project deleted."
  end

  private

  def set_project
    @project = current_user.projects.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description)
  end
end
