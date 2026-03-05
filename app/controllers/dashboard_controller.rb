class DashboardController < ApplicationController
  def index
    completed = Ticket.statuses.fetch("completed")
    @assigned_projects_count = current_user.projects.distinct.count

    @assigned_projects = current_user
      .projects
      .distinct
      .left_joins(:tickets)
      .group("projects.id")
      .select("projects.*")
      .select("COUNT(DISTINCT tickets.id) AS total_tickets_count")
      .select(Arel.sql("COUNT(DISTINCT CASE WHEN tickets.status <> #{completed} THEN tickets.id END) AS open_tickets_count"))
      .select("MAX(tickets.updated_at) AS last_ticket_activity_at")
      .order(updated_at: :desc)
      .limit(6)

    @recent_entries = current_user
      .time_entries
      .includes(:ticket, :project)
      .order(entry_date: :desc, updated_at: :desc)
      .limit(10)

    @pending_reports = MonthlyReport
      .where(user: current_user, status: :draft)
      .order(year: :desc, month: :desc)
      .limit(6)
    @pending_reports_count = @pending_reports.size

    @upcoming_deadline_projects = current_user
      .projects
      .distinct
      .where(project_type: :closed_scope)
      .where.not(deadline: nil)
      .where(deadline: Date.current..(Date.current + 45.days))
      .order(:deadline)
      .limit(8)

    @monthly_total = current_user.time_entries
                                 .where(entry_date: Date.current.beginning_of_month..Date.current.end_of_month)
                                 .sum(:hours)

    @weekly_total = current_user.time_entries
                                .where(entry_date: Date.current.beginning_of_week..Date.current.end_of_week)
                                .sum(:hours)
  end
end
