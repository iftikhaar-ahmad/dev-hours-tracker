class TimeEntriesController < ApplicationController
  before_action :set_time_entry, only: [:show, :edit, :update, :destroy]

  def index
    scoped_entries = policy_scope(TimeEntry)

    @projects_for_filter = Project.where(id: scoped_entries.select(:project_id)).order(:name)
    @tickets_for_filter = Ticket.where(id: scoped_entries.select(:ticket_id)).order(:ticket_number)
    @users_for_filter = User.where(id: scoped_entries.select(:user_id)).order(:name)
    @show_user_column = current_user.admin? || current_user.project_manager? || current_user.team_lead?

    filtered_entries = scoped_entries
    filtered_entries = filter_by_query(filtered_entries)
    filtered_entries = filter_by_project(filtered_entries)
    filtered_entries = filter_by_ticket(filtered_entries)
    filtered_entries = filter_by_user(filtered_entries)
    filtered_entries = filter_by_date_range(filtered_entries)

    @today_hours = filtered_entries.where(entry_date: Date.current).sum(:hours)
    @week_hours = filtered_entries.where(entry_date: Date.current.beginning_of_week..Date.current.end_of_week).sum(:hours)
    @month_hours = filtered_entries.where(entry_date: Date.current.beginning_of_month..Date.current.end_of_month).sum(:hours)
    @entries_count = filtered_entries.count
    @filters_applied = filter_params.values.any?(&:present?)
    @entries_per_page = 12
    @entries_total_pages = [(@entries_count.to_f / @entries_per_page).ceil, 1].max
    @entries_page = params[:page].to_i
    @entries_page = 1 if @entries_page <= 0
    @entries_page = @entries_total_pages if @entries_page > @entries_total_pages

    @time_entries = filtered_entries
                    .includes(:project, :ticket, :user)
                    .order(entry_date: :desc, updated_at: :desc)
                    .offset((@entries_page - 1) * @entries_per_page)
                    .limit(@entries_per_page)
  end

  def show
    authorize @time_entry
    @related_time_entries = policy_scope(TimeEntry)
                            .includes(:user)
                            .where(ticket_id: @time_entry.ticket_id)
                            .where.not(id: @time_entry.id)
                            .order(entry_date: :desc, updated_at: :desc)
                            .limit(5)
  end

  def new
    default_date = params.dig(:time_entry, :entry_date).presence || Date.current
    @time_entry = current_user.time_entries.new(entry_date: default_date)
    authorize @time_entry
    load_collections
  end

  def create
    @time_entry = current_user.time_entries.new(time_entry_params)
    authorize @time_entry

    if @time_entry.save
      redirect_to time_entries_path, notice: "Time entry logged."
    else
      load_collections
      flash.now[:alert] = @time_entry.errors.full_messages
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @time_entry
    load_collections
  end

  def update
    authorize @time_entry

    if @time_entry.update(time_entry_params)
      redirect_to time_entries_path, notice: "Time entry updated."
    else
      load_collections
      flash.now[:alert] = @time_entry.errors.full_messages
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @time_entry
    @time_entry.destroy
    redirect_to time_entries_path, notice: "Time entry removed."
  end

  def calendar
    scoped_entries = policy_scope(TimeEntry)
    @calendar_projects = Project.where(id: scoped_entries.select(:project_id)).order(:name)
    @calendar_users = User.where(id: scoped_entries.select(:user_id)).order(:name)
    @show_user_filter = current_user.admin? || current_user.project_manager? || current_user.team_lead?

    filtered_entries = scoped_entries
    project_id = params[:project_id].presence
    user_id = params[:user_id].presence
    filtered_entries = filtered_entries.where(project_id: project_id) if project_id.present?
    filtered_entries = filtered_entries.where(user_id: user_id) if user_id.present? && @show_user_filter

    @calendar_month = parse_calendar_month
    @month_start = @calendar_month.beginning_of_month
    @month_end = @calendar_month.end_of_month

    grid_start = @month_start.beginning_of_week(:monday)
    grid_end = @month_end.end_of_week(:monday)
    @calendar_days = (grid_start..grid_end).to_a

    calendar_entries = filtered_entries
                       .includes(:project, :ticket, :user)
                       .where(entry_date: grid_start..grid_end)
                       .order(entry_date: :asc, updated_at: :desc)

    @entries_by_date = calendar_entries.group_by(&:entry_date)
    @daily_hours = calendar_entries.group_by(&:entry_date).transform_values { |entries| entries.sum(&:hours) }

    month_entries = filtered_entries.where(entry_date: @month_start..@month_end)
    @month_total_hours = month_entries.sum(:hours)
    @month_entries_count = month_entries.count
    @active_days_count = month_entries.select(:entry_date).distinct.count
    @average_hours_per_active_day = @active_days_count.positive? ? (@month_total_hours.to_f / @active_days_count).round(2) : 0
    @projects_in_month = month_entries.select(:project_id).distinct.count

    busiest_day_pair = month_entries.group(:entry_date).sum(:hours).max_by { |_date, hours| hours }
    @busiest_day = busiest_day_pair&.first
    @busiest_day_hours = busiest_day_pair&.last || 0

    min_year = scoped_entries.minimum(:entry_date)&.year || Date.current.year
    max_year = scoped_entries.maximum(:entry_date)&.year || Date.current.year
    year_start = [min_year, Date.current.year - 2].min
    year_end = [max_year, Date.current.year + 2].max
    @calendar_year_options = (year_start..year_end).to_a

    relevant_project_ids = if project_id.present?
                             [project_id.to_i]
                           else
                             @calendar_projects.pluck(:id)
                           end

    @scheduled_dates = Hash.new { |hash, key| hash[key] = [] }
    project_name_lookup = Project.where(id: relevant_project_ids).pluck(:id, :name).to_h

    ProjectSchedule.where(project_id: relevant_project_ids)
                   .where("week_start_date <= ? AND week_end_date >= ?", grid_end, grid_start)
                   .find_each do |schedule|
      project_name = project_name_lookup[schedule.project_id]
      next if project_name.blank?

      (schedule.week_start_date..schedule.week_end_date).each do |day|
        next if day < grid_start || day > grid_end

        @scheduled_dates[day] << project_name unless @scheduled_dates[day].include?(project_name)
      end
    end

    @project_deadlines_by_date = Hash.new { |hash, key| hash[key] = [] }
    Project.where(id: relevant_project_ids)
           .where(deadline: grid_start..grid_end)
           .pluck(:deadline, :name)
           .each do |deadline, project_name|
      @project_deadlines_by_date[deadline] << project_name
    end
  end

  private

  def set_time_entry
    @time_entry = TimeEntry.find(params[:id])
  end

  def load_collections
    @projects = if current_user.manager?
                  Project.active.order(:name)
                else
                  current_user.projects.active.order(:name)
                end
    @tickets = Ticket.where(project: @projects).order(:ticket_number)
  end

  def time_entry_params
    params.require(:time_entry).permit(:project_id, :ticket_id, :hours, :entry_date, :notes)
  end

  def filter_params
    params.permit(:q, :project_id, :ticket_id, :user_id, :date_from, :date_to)
  end

  def filter_by_query(scope)
    query = filter_params[:q].to_s.strip
    return scope if query.blank?

    sanitized = ActiveRecord::Base.sanitize_sql_like(query)
    scope.joins(:project, :ticket, :user).where(
      "tickets.ticket_number ILIKE :q OR tickets.title ILIKE :q OR projects.name ILIKE :q OR users.name ILIKE :q OR time_entries.notes ILIKE :q",
      q: "%#{sanitized}%"
    )
  end

  def filter_by_project(scope)
    project_id = filter_params[:project_id].presence
    return scope if project_id.blank?

    scope.where(project_id: project_id)
  end

  def filter_by_ticket(scope)
    ticket_id = filter_params[:ticket_id].presence
    return scope if ticket_id.blank?

    scope.where(ticket_id: ticket_id)
  end

  def filter_by_user(scope)
    user_id = filter_params[:user_id].presence
    return scope if user_id.blank?
    return scope unless @show_user_column

    scope.where(user_id: user_id)
  end

  def filter_by_date_range(scope)
    filtered = scope

    date_from = parse_date(filter_params[:date_from])
    date_to = parse_date(filter_params[:date_to])

    filtered = filtered.where("entry_date >= ?", date_from) if date_from.present?
    filtered = filtered.where("entry_date <= ?", date_to) if date_to.present?

    filtered
  end

  def parse_date(value)
    return nil if value.blank?

    Date.parse(value)
  rescue ArgumentError
    nil
  end

  def parse_calendar_month
    month = params[:month].to_i
    year = params[:year].to_i
    month = Date.current.month unless month.between?(1, 12)
    year = Date.current.year if year <= 0

    Date.new(year, month, 1)
  rescue ArgumentError
    Date.current.beginning_of_month
  end
end
