module MonthlyReportsHelper
  def monthly_report_slack_draft(report:, entries_count:, active_days_count:, avg_hours_per_day:, project_hours:, ticket_hours:)
    month_label = "#{Date::MONTHNAMES[report.month]} #{report.year}"
    project_lines = project_hours.first(5).map { |row| "• #{row[:project_name]}: #{row[:hours]}h" }
    ticket_lines = ticket_hours.first(5).map { |row| "• #{row[:ticket_number]} (#{row[:ticket_title]}): #{row[:hours]}h" }

    [
      "*#{report.user.name} — #{month_label} Monthly Report*",
      "Period: #{report.period_start.strftime('%b %-d')} to #{report.period_end.strftime('%b %-d, %Y')}",
      "Status: #{report.status.humanize}",
      "Total Hours: #{report.total_hours}h",
      "Entries: #{entries_count}",
      "Active Days: #{active_days_count}",
      "Avg / Active Day: #{avg_hours_per_day}h",
      "",
      "*Top Projects*",
      (project_lines.presence || ["• No project activity"]).join("\n"),
      "",
      "*Top Tickets*",
      (ticket_lines.presence || ["• No ticket activity"]).join("\n")
    ].join("\n")
  end

  def monthly_report_project_slack_draft(report:, project_breakdown:)
    [
      "*#{report.user.name} — #{Date::MONTHNAMES[report.month]} #{report.year} | #{project_breakdown[:project_name]}*",
      "Period: #{report.period_start.strftime('%b %-d')} to #{report.period_end.strftime('%b %-d, %Y')}",
      "Project Hours: #{project_breakdown[:total_hours]}h",
      "Entries: #{project_breakdown[:entries_count]}",
      "Active Days: #{project_breakdown[:active_days_count]}",
      "Tickets Worked: #{project_breakdown[:tickets_count]}",
      "",
      "*Top Tickets*",
      (
        project_breakdown[:top_tickets].map do |row|
          "• #{row[:ticket_number]} (#{row[:ticket_title]}): #{row[:hours]}h"
        end.presence || ["• No ticket activity"]
      ).join("\n")
    ].join("\n")
  end
end
