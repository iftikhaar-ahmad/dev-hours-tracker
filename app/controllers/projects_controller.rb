class ProjectsController < ApplicationController
  before_action :set_project, only: [:show, :edit, :update, :destroy]

  def index
    scoped = apply_filters(policy_scope(Project))
    @filters_applied = filters_applied?

    @projects_count = scoped.count
    @status_counts = scoped.group(:status).count
    @active_count = @status_counts.fetch("active", 0)
    @paused_count = @status_counts.fetch("paused", 0)
    @completed_count = @status_counts.fetch("completed", 0)
    @archived_count = @status_counts.fetch("archived", 0)

    @projects_per_page = 12
    @projects_total_pages = [(@projects_count.to_f / @projects_per_page).ceil, 1].max
    @projects_page = params[:page].to_i
    @projects_page = 1 if @projects_page <= 0
    @projects_page = @projects_total_pages if @projects_page > @projects_total_pages

    @projects = apply_sort(with_metrics(scoped))
      .offset((@projects_page - 1) * @projects_per_page)
      .limit(@projects_per_page)
      .includes(project_memberships: :user)
  end

  def show
    authorize @project
    @memberships = @project.project_memberships.includes(:user)
    @tickets = @project.tickets.order(updated_at: :desc)
    @schedules = @project.project_schedules.order(week_start_date: :asc)
  end

  def new
    @project = Project.new
    authorize @project
  end

  def create
    @project = Project.new(normalized_project_params)
    authorize @project

    if @project.save
      redirect_to @project, notice: "Project created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @project
  end

  def update
    authorize @project

    if @project.update(normalized_project_params)
      redirect_to @project, notice: "Project updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @project
    @project.destroy!
    redirect_to projects_path, notice: "Project deleted."
  rescue ActiveRecord::RecordNotDestroyed => e
    redirect_to @project, alert: e.record.errors.full_messages.presence || ["Unable to delete project."]
  rescue ActiveRecord::DeleteRestrictionError
    redirect_to @project, alert: "Cannot delete project with linked time entries. Remove ticket time entries first."
  end

  private

  def set_project
    @project = Project.find(params[:id])
  end

  def project_params
    params.require(:project).permit(:name, :description, :project_type, :start_date, :deadline, :status, :decided_hours)
  end

  def filter_params
    params.permit(:q, :project_type, :status, :sort_by, :sort_dir)
  end

  def apply_filters(scope)
    scoped = scope

    if filter_params[:q].present?
      query = "%#{filter_params[:q].strip}%"
      scoped = scoped.where("projects.name ILIKE :q OR projects.description ILIKE :q", q: query)
    end

    if filter_params[:project_type].present? && Project.project_types.key?(filter_params[:project_type])
      scoped = scoped.where(project_type: filter_params[:project_type])
    end

    if filter_params[:status].present? && Project.statuses.key?(filter_params[:status])
      scoped = scoped.where(status: filter_params[:status])
    end

    scoped
  end

  def filters_applied?
    filter_params.slice(:q, :project_type, :status).values.any?(&:present?)
  end

  def with_metrics(scope)
    completed = Ticket.statuses.fetch("completed")
    blocked = Ticket.statuses.fetch("blocked")

    scope
      .left_joins(:tickets)
      .group("projects.id")
      .select("projects.*")
      .select("COUNT(DISTINCT tickets.id) AS total_tickets_count")
      .select(Arel.sql("COUNT(DISTINCT CASE WHEN tickets.status <> #{completed} THEN tickets.id END) AS open_tickets_count"))
      .select(Arel.sql("COUNT(DISTINCT CASE WHEN tickets.status = #{blocked} THEN tickets.id END) AS blocked_tickets_count"))
      .select("MAX(tickets.updated_at) AS last_ticket_activity_at")
  end

  def apply_sort(scope)
    direction = filter_params[:sort_dir] == "asc" ? "ASC" : "DESC"

    case filter_params[:sort_by]
    when "name"
      scope.reorder(Arel.sql("projects.name #{direction}, projects.updated_at DESC"))
    when "status"
      scope.reorder(Arel.sql("projects.status #{direction}, projects.updated_at DESC"))
    when "open_tickets"
      scope.reorder(Arel.sql("open_tickets_count #{direction}, total_tickets_count DESC"))
    when "deadline"
      scope.reorder(Arel.sql("projects.deadline #{direction} NULLS LAST, projects.updated_at DESC"))
    when "last_activity"
      scope.reorder(Arel.sql("COALESCE(last_ticket_activity_at, projects.updated_at) #{direction}"))
    else
      scope.reorder(Arel.sql("projects.updated_at DESC"))
    end
  end

  def normalized_project_params
    attributes = project_params.to_h
    if attributes["project_type"] == "scheduled"
      attributes["start_date"] = nil
      attributes["deadline"] = nil
    end

    attributes
  end
end
