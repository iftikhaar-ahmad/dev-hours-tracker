class AnalyticsController < ApplicationController
  def index
    authorize :analytics, :index?

    base_scope = policy_scope(TimeEntry)
    @show_user_filter = current_user.manager? || current_user.team_lead?
    @projects_for_filter = policy_scope(Project).order(:name)
    @users_for_filter = users_for_filter

    start_date = parse_month_year_date(:start, default_date: 5.months.ago.to_date)
    end_date = parse_month_year_date(:end, default_date: Date.current)
    if start_date > end_date
      start_date, end_date = end_date.beginning_of_month, start_date.end_of_month
    end

    @start_date = start_date.beginning_of_month
    @end_date = end_date.end_of_month

    scoped_entries = base_scope.where(entry_date: @start_date..@end_date)
    scoped_entries = scoped_entries.where(project_id: filter_params[:project_id]) if filter_params[:project_id].present?
    if @show_user_filter && filter_params[:user_id].present?
      scoped_entries = scoped_entries.where(user_id: filter_params[:user_id])
    end

    @entries = scoped_entries.includes(:project, :ticket, :user)
    @filters_applied = filters_applied?
    @no_results = @entries.none?

    @total_hours = @entries.sum(:hours).to_f.round(2)
    @entries_count = @entries.count
    @active_projects_count = @entries.select(:project_id).distinct.count
    @active_users_count = @entries.select(:user_id).distinct.count
    @active_days_count = @entries.select(:entry_date).distinct.count
    @average_hours_per_active_day = if @active_days_count.positive?
      (@total_hours / @active_days_count).round(2)
    else
      0
    end

    @hours_by_month = @entries.group_by_month(:entry_date, format: "%b %Y").sum(:hours)
    @hours_by_project = hours_by_project_chart(@entries)
    @estimated_vs_actual = estimated_vs_actual_rows(@entries)
    @variance_chart_data = variance_chart_data(@estimated_vs_actual)
    @top_projects = top_projects(@entries)
    @top_users = top_users(@entries)
    @busiest_day = busiest_day(@entries)
    @year_options = year_options(base_scope)
  end

  private

  def filter_params
    params.permit(:start_month, :start_year, :end_month, :end_year, :project_id, :user_id)
  end

  def parse_month_year_date(prefix, default_date:)
    month = filter_params["#{prefix}_month"].to_i
    year = filter_params["#{prefix}_year"].to_i
    month = default_date.month unless month.between?(1, 12)
    year = default_date.year if year <= 0
    Date.new(year, month, 1)
  rescue ArgumentError
    default_date.beginning_of_month
  end

  def filters_applied?
    filter_params.values.any?(&:present?)
  end

  def year_options(scope)
    years = scope.pluck(Arel.sql("EXTRACT(YEAR FROM entry_date)::int"))
    years << Date.current.year
    years.uniq.sort.reverse
  end

  def hours_by_project_chart(scope)
    grouped = scope
      .joins(:project)
      .group("projects.id", "projects.name")
      .sum(:hours)

    grouped.each_with_object({}) do |((project_id, project_name), hours), chart_data|
      label = chart_data.key?(project_name) ? "#{project_name} ##{project_id}" : project_name
      chart_data[label] = hours
    end
  end

  def estimated_vs_actual_rows(scope)
    rows = scope
      .joins(ticket: :project)
      .group("tickets.id", "tickets.ticket_number", "tickets.estimated_hours", "projects.name")
      .pluck(
        "tickets.ticket_number",
        "projects.name",
        Arel.sql("COALESCE(tickets.estimated_hours, 0)"),
        Arel.sql("SUM(time_entries.hours)")
      )

    rows.map do |ticket_number, project_name, estimated, actual|
      estimated_value = estimated.to_f
      actual_value = actual.to_f
      variance = (actual_value - estimated_value).round(2)

      {
        ticket_number: ticket_number,
        project_name: project_name,
        estimated_hours: estimated_value.round(2),
        actual_hours: actual_value.round(2),
        variance_hours: variance,
        state: if estimated_value.zero?
          :no_estimate
        elsif variance > 0
          :over
        elsif variance < 0
          :under
        else
          :on_track
        end
      }
    end.sort_by { |row| -row[:variance_hours] }.first(25)
  end

  def variance_chart_data(rows)
    rows
      .sort_by { |row| -row[:variance_hours].abs }
      .first(12)
      .each_with_object({}) do |row, data|
      data[row[:ticket_number]] = row[:variance_hours]
    end
  end

  def top_projects(scope)
    scope
      .except(:includes, :preload, :eager_load)
      .unscope(:select, :group, :order)
      .joins(:project)
      .group("projects.id", "projects.name")
      .reselect(
        "projects.id AS project_id",
        "projects.name AS project_name",
        "SUM(time_entries.hours) AS total_hours",
        "COUNT(time_entries.id) AS entries_count",
        "MAX(time_entries.entry_date) AS last_entry_date"
      )
      .order(Arel.sql("SUM(time_entries.hours) DESC"))
      .limit(8)
  end

  def top_users(scope)
    scope
      .except(:includes, :preload, :eager_load)
      .unscope(:select, :group, :order)
      .joins(:user)
      .group("users.id", "users.name")
      .reselect(
        "users.id AS user_id",
        "users.name AS user_name",
        "SUM(time_entries.hours) AS total_hours",
        "COUNT(time_entries.id) AS entries_count",
        "MAX(time_entries.entry_date) AS last_entry_date"
      )
      .order(Arel.sql("SUM(time_entries.hours) DESC"))
      .limit(8)
  end

  def busiest_day(scope)
    scope
      .group(:entry_date)
      .order(Arel.sql("SUM(time_entries.hours) DESC"))
      .limit(1)
      .sum(:hours)
      .first
  end

  def users_for_filter
    if current_user.manager?
      User.order(:name)
    elsif current_user.team_lead?
      User.where(id: current_user.developers.select(:id)).or(User.where(id: current_user.id)).order(:name)
    else
      User.where(id: current_user.id)
    end
  end
end
