class ProjectSchedulesController < ApplicationController
  before_action :set_project
  before_action :set_schedule, only: [:update, :destroy]

  def create
    authorize @project, :update?
    schedule = @project.project_schedules.new(schedule_params)

    if schedule.save
      redirect_to @project, notice: "Schedule added."
    else
      redirect_to @project, alert: schedule.errors.full_messages
    end
  end

  def update
    authorize @project, :update?

    if @schedule.update(schedule_params)
      redirect_to @project, notice: "Schedule updated."
    else
      redirect_to @project, alert: @schedule.errors.full_messages
    end
  end

  def destroy
    authorize @project, :update?
    @schedule.destroy
    redirect_to @project, notice: "Schedule removed."
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_schedule
    @schedule = @project.project_schedules.find(params[:id])
  end

  def schedule_params
    params.require(:project_schedule).permit(:week_start_date, :week_end_date, :allocated_hours)
  end
end
