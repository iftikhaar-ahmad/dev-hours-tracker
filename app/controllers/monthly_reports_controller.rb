class MonthlyReportsController < ApplicationController
  before_action :set_monthly_report, only: [:show, :destroy]

  def index
    base_scope = policy_scope(MonthlyReport)
    filtered_scope = apply_filters(base_scope)

    @show_scope_toggle = current_user.manager? || current_user.team_lead?
    @show_user_filter = current_user.manager? || current_user.team_lead?
    @show_generate_user_selector = current_user.manager? || current_user.team_lead?
    @users_for_filter = users_for_filter(base_scope)
    @users_for_generation = users_for_generation
    @report_year_options = report_year_options(base_scope)
    @filters_applied = filters_applied?

    @reports_count = filtered_scope.count
    @total_hours_sum = filtered_scope.sum(:total_hours)

    @reports_per_page = 12
    @reports_total_pages = [(@reports_count.to_f / @reports_per_page).ceil, 1].max
    @reports_page = params[:page].to_i
    @reports_page = 1 if @reports_page <= 0
    @reports_page = @reports_total_pages if @reports_page > @reports_total_pages

    @monthly_reports = apply_sort(filtered_scope)
      .offset((@reports_page - 1) * @reports_per_page)
      .limit(@reports_per_page)
      .includes(:user)
  end

  def show
    authorize @monthly_report
    @entries = @monthly_report.user
      .time_entries
      .where(entry_date: @monthly_report.period_start..@monthly_report.period_end)
      .includes(:project, :ticket)

    @daily_groups = @entries.group_by(&:entry_date).sort_by { |entry_date, _| entry_date }.reverse
    @project_hours = @entries
      .group_by { |entry| [entry.project_id, entry.project.name] }
      .map { |(project_id, project_name), entries| { project_id:, project_name:, hours: entries.sum(&:hours).to_f.round(2) } }
      .sort_by { |row| -row[:hours] }
    @ticket_hours = @entries
      .group_by { |entry| [entry.ticket_id, entry.ticket.ticket_number, entry.ticket.title] }
      .map do |(ticket_id, ticket_number, ticket_title), entries|
        { ticket_id:, ticket_number:, ticket_title:, hours: entries.sum(&:hours).to_f.round(2) }
      end
      .sort_by { |row| -row[:hours] }

    @project_breakdowns = @entries
      .group_by { |entry| [entry.project_id, entry.project.name] }
      .map do |(project_id, project_name), project_entries|
        ticket_rows = project_entries
          .group_by { |entry| [entry.ticket_id, entry.ticket.ticket_number, entry.ticket.title] }
          .map do |(ticket_id, ticket_number, ticket_title), ticket_entries|
            { ticket_id:, ticket_number:, ticket_title:, hours: ticket_entries.sum(&:hours).to_f.round(2) }
          end
          .sort_by { |row| -row[:hours] }

        {
          project_id: project_id,
          project_name: project_name,
          total_hours: project_entries.sum(&:hours).to_f.round(2),
          entries_count: project_entries.size,
          active_days_count: project_entries.map(&:entry_date).uniq.size,
          tickets_count: ticket_rows.size,
          top_tickets: ticket_rows.first(5),
          last_activity_at: project_entries.map(&:updated_at).compact.max
        }
      end
      .sort_by { |row| -row[:total_hours] }

    @default_project_breakdown_id = @project_breakdowns
      .max_by { |row| row[:last_activity_at] || Time.at(0) }
      &.dig(:project_id)

    @entries_count = @entries.size
    @active_days_count = @entries.map(&:entry_date).uniq.size
    @average_hours_per_active_day = if @active_days_count.positive?
      (@monthly_report.total_hours.to_f / @active_days_count).round(2)
    else
      0
    end
  end

  def create
    target_user = report_user_for_generation
    report = Reports::GenerateMonthlyReport.call(
      user: target_user,
      month: params[:month]&.to_i || Date.current.month,
      year: params[:year]&.to_i || Date.current.year
    )
    authorize report

    redirect_to monthly_report_path(report), notice: "Report generated for #{target_user.name} from current time entries."
  end

  def destroy
    authorize @monthly_report
    report_owner_name = @monthly_report.user.name
    report_period = "#{Date::MONTHNAMES[@monthly_report.month]} #{@monthly_report.year}"
    @monthly_report.destroy!

    redirect_to monthly_reports_path, notice: "Deleted #{report_owner_name}'s #{report_period} report."
  end

  private

  def set_monthly_report
    @monthly_report = MonthlyReport.find(params[:id])
  end

  def filter_params
    params.permit(:q, :month, :year, :user_id, :view_scope, :sort_by, :sort_dir)
  end

  def apply_filters(scope)
    scoped = scope.joins(:user)
    filters = filter_params

    if filters[:q].present?
      query = "%#{filters[:q].strip}%"
      scoped = scoped.where("users.name ILIKE ?", query)
    end

    if filters[:month].present?
      scoped = scoped.where(month: filters[:month].to_i)
    end

    if filters[:year].present?
      scoped = scoped.where(year: filters[:year].to_i)
    end

    if filters[:user_id].present?
      scoped = scoped.where(user_id: filters[:user_id].to_i)
    end

    apply_view_scope(scoped)
  end

  def apply_view_scope(scope)
    return scope unless current_user.manager? || current_user.team_lead?

    case filter_params[:view_scope]
    when "mine"
      scope.where(user_id: current_user.id)
    when "team"
      if current_user.team_lead?
        team_ids = current_user.developers.select(:id)
        scope.where(user_id: team_ids)
      else
        scope.where.not(user_id: current_user.id)
      end
    else
      scope
    end
  end

  def apply_sort(scope)
    direction = filter_params[:sort_dir] == "asc" ? :asc : :desc

    case filter_params[:sort_by]
    when "developer"
      scope.reorder(Arel.sql("users.name #{direction}"), year: :desc, month: :desc)
    when "hours"
      scope.reorder(total_hours: direction, year: :desc, month: :desc)
    when "updated"
      scope.reorder(updated_at: direction, year: :desc, month: :desc)
    else
      scope.reorder(year: :desc, month: :desc, updated_at: :desc)
    end
  end

  def filters_applied?
    filter_params.slice(:q, :month, :year, :user_id, :view_scope, :sort_by, :sort_dir).values.any?(&:present?)
  end

  def users_for_filter(scope)
    return [] unless current_user.manager? || current_user.team_lead?

    User.where(id: scope.select(:user_id).distinct).order(:name)
  end

  def report_year_options(scope)
    years = scope.distinct.order(year: :desc).pluck(:year)
    years << Date.current.year
    years.uniq.sort.reverse
  end

  def users_for_generation
    if current_user.manager?
      User.order(:name)
    elsif current_user.team_lead?
      User.where(id: current_user.developers.select(:id)).or(User.where(id: current_user.id)).order(:name)
    else
      User.where(id: current_user.id)
    end
  end

  def report_user_for_generation
    requested_id = params[:user_id].to_i
    return current_user if requested_id <= 0

    users_for_generation.find_by(id: requested_id) || current_user
  end
end
