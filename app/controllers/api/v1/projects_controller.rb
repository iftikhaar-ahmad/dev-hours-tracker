class Api::V1::ProjectsController < Api::V1::BaseController
  def index
    projects = policy_scope(Project).includes(:users, :tickets)
    render json: projects.as_json(include: [:users, :tickets])
  end

  def show
    project = Project.find(params[:id])
    authorize project
    render json: project.as_json(include: [:users, :tickets, :project_schedules])
  end

  def create
    project = Project.new(project_params)
    authorize project

    if project.save
      render json: project, status: :created
    else
      render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    project = Project.find(params[:id])
    authorize project

    if project.update(project_params)
      render json: project
    else
      render json: { errors: project.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    project = Project.find(params[:id])
    authorize project

    project.destroy!
    head :no_content
  rescue ActiveRecord::RecordNotDestroyed => e
    render json: { errors: e.record.errors.full_messages }, status: :unprocessable_entity
  end

  private

  def project_params
    params.require(:project).permit(:name, :description, :project_type, :start_date, :deadline, :status, :decided_hours)
  end
end
