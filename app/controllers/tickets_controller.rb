class TicketsController < ApplicationController
  before_action :set_ticket, only: [:show, :edit, :update, :destroy]

  def index
    scoped_tickets = policy_scope(Ticket)
    @projects_for_filter = Project.where(id: scoped_tickets.select(:project_id)).order(:name)

    filtered_tickets = scoped_tickets
    filtered_tickets = filter_by_query(filtered_tickets)
    filtered_tickets = filter_by_project(filtered_tickets)
    filtered_tickets = filter_by_enum(filtered_tickets, :work_type)
    filtered_tickets = filter_by_enum(filtered_tickets, :status)
    filtered_tickets = filter_by_enum(filtered_tickets, :priority)

    @tickets_count = filtered_tickets.count
    @tickets_per_page = 12
    @tickets_total_pages = [(@tickets_count.to_f / @tickets_per_page).ceil, 1].max
    @tickets_page = params[:page].to_i
    @tickets_page = 1 if @tickets_page <= 0
    @tickets_page = @tickets_total_pages if @tickets_page > @tickets_total_pages

    @tickets = with_metrics(filtered_tickets)
    @tickets = @tickets
      .order(updated_at: :desc)
      .offset((@tickets_page - 1) * @tickets_per_page)
      .limit(@tickets_per_page)

    @filters_applied = filter_params.values.any?(&:present?)
  end

  def show
    authorize @ticket
    @time_entries = @ticket.time_entries.includes(:user).order(entry_date: :desc).limit(20)
    @logged_hours_total = @ticket.time_entries.sum(:hours)
    @time_entries_count = @ticket.time_entries.count
    @last_entry_date = @ticket.time_entries.maximum(:entry_date)
  end

  def new
    @ticket = Ticket.new
    authorize @ticket
    load_form_dependencies
  end

  def create
    @ticket = Ticket.new(ticket_params)
    authorize @ticket

    if @ticket.save
      redirect_to @ticket, notice: "Ticket created."
    else
      load_form_dependencies
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @ticket
    load_form_dependencies
  end

  def update
    authorize @ticket

    if @ticket.update(ticket_params)
      redirect_to @ticket, notice: "Ticket updated."
    else
      load_form_dependencies
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @ticket
    @ticket.destroy!
    redirect_to tickets_path, notice: "Ticket deleted."
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::DeleteRestrictionError
    redirect_to @ticket, alert: "Cannot delete ticket with linked time entries."
  end

  private

  def set_ticket
    @ticket = Ticket.find(params[:id])
  end

  def ticket_params
    params.require(:ticket).permit(
      :project_id,
      :project_schedule_id,
      :work_type,
      :ticket_number,
      :title,
      :description,
      :estimated_hours,
      :decided_hours,
      :start_date,
      :deadline,
      :priority,
      :status
    )
  end

  def load_form_dependencies
    @projects = policy_scope(Project).order(:name)
    @project_schedules = ProjectSchedule
      .includes(:project)
      .where(project_id: @projects.select(:id))
      .order(:week_start_date)
  end

  def filter_params
    params.permit(:q, :project_id, :work_type, :status, :priority)
  end

  def filter_by_query(scope)
    query = filter_params[:q].to_s.strip
    return scope if query.blank?

    sanitized = ActiveRecord::Base.sanitize_sql_like(query)
    scope.joins(:project).where(
      "tickets.ticket_number ILIKE :q OR tickets.title ILIKE :q OR tickets.description ILIKE :q OR projects.name ILIKE :q",
      q: "%#{sanitized}%"
    )
  end

  def filter_by_project(scope)
    project_id = filter_params[:project_id].presence
    return scope if project_id.blank?

    scope.where(project_id: project_id)
  end

  def filter_by_enum(scope, field)
    value = filter_params[field].to_s
    return scope if value.blank?
    return scope unless Ticket.public_send(field.to_s.pluralize).key?(value)

    scope.where(field => Ticket.public_send(field.to_s.pluralize)[value])
  end

  def with_metrics(scope)
    scope
      .left_joins(:time_entries)
      .select(
        "tickets.*",
        "COALESCE(SUM(time_entries.hours), 0) AS logged_hours_total",
        "COUNT(time_entries.id) AS time_entries_count"
      )
      .group("tickets.id")
      .includes(:project, :project_schedule)
  end
end
