class PlanningCalendarController < ApplicationController
  def index
    authorize :planning_calendar, :index?

    @calendar_month = parse_calendar_month
    @month_start = @calendar_month.beginning_of_month
    @month_end = @calendar_month.end_of_month
    grid_start = @month_start.beginning_of_week(:monday)
    grid_end = @month_end.end_of_week(:monday)
    @calendar_days = (grid_start..grid_end).to_a

    scoped_projects = policy_scope(Project)
    @projects_for_filter = scoped_projects.order(:name)
    @conflicts_only = ActiveModel::Type::Boolean.new.cast(params[:conflicts_only])

    selected_project_id = params[:project_id].presence
    if selected_project_id.present?
      scoped_projects = scoped_projects.where(id: selected_project_id)
    end

    project_ids = scoped_projects.pluck(:id)
    project_name_lookup = scoped_projects.pluck(:id, :name).to_h

    schedules = ProjectSchedule.where(project_id: project_ids)
                              .where("week_start_date <= ? AND week_end_date >= ?", grid_end, grid_start)

    @scheduled_projects_by_date = Hash.new { |hash, key| hash[key] = {} }
    schedules.find_each do |schedule|
      project_name = project_name_lookup[schedule.project_id]
      next if project_name.blank?

      (schedule.week_start_date..schedule.week_end_date).each do |day|
        next if day < grid_start || day > grid_end

        @scheduled_projects_by_date[day][schedule.project_id] = project_name
      end
    end

    @deadlines_by_date = Hash.new { |hash, key| hash[key] = {} }
    scoped_projects.where(deadline: grid_start..grid_end).pluck(:deadline, :id, :name).each do |deadline, project_id, project_name|
      @deadlines_by_date[deadline][project_id] = project_name
    end

    @scheduled_projects_by_date.transform_values! { |projects| projects.map { |id, name| { id:, name: } } }
    @deadlines_by_date.transform_values! { |projects| projects.map { |id, name| { id:, name: } } }

    @project_legend = build_project_legend

    @scheduled_weeks_count = schedules.count
    @scheduled_days_count = @scheduled_projects_by_date.keys.count
    @deadline_days_count = @deadlines_by_date.keys.count
    @deadlines_count = @deadlines_by_date.values.sum(&:size)
  end

  private

  def parse_calendar_month
    month = params[:month].to_i
    year = params[:year].to_i
    month = Date.current.month unless month.between?(1, 12)
    year = Date.current.year if year <= 0

    Date.new(year, month, 1)
  rescue ArgumentError
    Date.current.beginning_of_month
  end

  def build_project_legend
    project_ids = []

    @scheduled_projects_by_date.each do |date, projects|
      next unless date.month == @calendar_month.month

      project_ids.concat(projects.map { |project| project[:id] })
    end

    @deadlines_by_date.each do |date, projects|
      next unless date.month == @calendar_month.month

      project_ids.concat(projects.map { |project| project[:id] })
    end

    unique_ids = project_ids.uniq
    return [] if unique_ids.empty?

    policy_scope(Project).where(id: unique_ids).order(:name).pluck(:id, :name).map do |id, name|
      { id:, name: }
    end
  end
end
