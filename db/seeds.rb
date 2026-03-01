admin = User.find_or_create_by!(email: "admin@devtrack.local") do |user|
  user.name = "System Admin"
  user.password = "Password123!"
  user.role = :admin
  user.timezone = "UTC"
end

team_lead = User.find_or_create_by!(email: "lead@devtrack.local") do |user|
  user.name = "Team Lead"
  user.password = "Password123!"
  user.role = :team_lead
  user.timezone = "UTC"
end

developer_one = User.find_or_create_by!(email: "dev@devtrack.local") do |user|
  user.name = "Developer One"
  user.password = "Password123!"
  user.role = :developer
  user.timezone = "UTC"
end

developer_two = User.find_or_create_by!(email: "dev2@devtrack.local") do |user|
  user.name = "Developer Two"
  user.password = "Password123!"
  user.role = :developer
  user.timezone = "UTC"
end

[developer_one, developer_two].each do |developer|
  developer.update!(team_lead: team_lead)
end

scheduled_project = Project.find_or_initialize_by(name: "DEVTRACK Platform")
scheduled_project.assign_attributes(
  description: "Core SaaS platform workstream for tracking, reporting, and planning.",
  project_type: :scheduled,
  status: :active,
  start_date: nil,
  deadline: nil,
  decided_hours: 420
)
scheduled_project.save!

client_project = Project.find_or_initialize_by(name: "Client Portal Revamp")
client_project.assign_attributes(
  description: "Customer-facing portal redesign and workflow modernization.",
  project_type: :closed_scope,
  status: :active,
  start_date: 6.months.ago.to_date.beginning_of_month,
  deadline: 2.months.from_now.to_date.end_of_month,
  decided_hours: 520
)
client_project.save!

integration_project = Project.find_or_initialize_by(name: "Data Sync Migration")
integration_project.assign_attributes(
  description: "Migration of legacy integrations and reliability hardening.",
  project_type: :closed_scope,
  status: :paused,
  start_date: 5.months.ago.to_date.beginning_of_month,
  deadline: 1.month.from_now.to_date.end_of_month,
  decided_hours: 300
)
integration_project.save!

[
  [scheduled_project, team_lead, :project_lead, 40],
  [scheduled_project, developer_one, :contributor, 70],
  [scheduled_project, developer_two, :contributor, 60],
  [client_project, team_lead, :project_lead, 35],
  [client_project, developer_one, :contributor, 65],
  [integration_project, team_lead, :project_lead, 20],
  [integration_project, developer_two, :contributor, 55]
].each do |project, user, role, allocation|
  membership = ProjectMembership.find_or_initialize_by(project: project, user: user)
  membership.role = role
  membership.allocation_percentage = allocation
  membership.joined_at = 6.months.ago.to_date.beginning_of_month
  membership.save!
end

schedule_starts = (0..7).map { |offset| (offset.weeks.ago.to_date).beginning_of_week(:monday) }.uniq.sort
schedule_starts.each do |week_start|
  schedule = ProjectSchedule.find_or_initialize_by(project: scheduled_project, week_start_date: week_start)
  schedule.week_end_date = week_start + 6.days
  schedule.allocated_hours = 120
  schedule.save!
end

current_schedule = ProjectSchedule.find_by!(project: scheduled_project, week_start_date: Date.current.beginning_of_week(:monday))

scheduled_ticket = Ticket.find_or_initialize_by(project: scheduled_project, ticket_number: "DV-101")
scheduled_ticket.assign_attributes(
  title: "Build monthly reporting flow",
  description: "Improve draft report generation and manager visibility flows.",
  work_type: :scheduled_week,
  project_schedule: current_schedule,
  priority: :high,
  status: :in_progress,
  estimated_hours: 24,
  decided_hours: 30,
  start_date: nil,
  deadline: nil
)
scheduled_ticket.save!

portal_ticket = Ticket.find_or_initialize_by(project: client_project, ticket_number: "CP-204")
portal_ticket.assign_attributes(
  title: "Portal dashboard performance improvements",
  description: "Optimize slow API sections and ship caching for key widgets.",
  work_type: :closed_scope,
  priority: :critical,
  status: :in_progress,
  estimated_hours: 90,
  decided_hours: 110,
  start_date: client_project.start_date,
  deadline: client_project.deadline
)
portal_ticket.save!

integration_ticket = Ticket.find_or_initialize_by(project: integration_project, ticket_number: "DS-310")
integration_ticket.assign_attributes(
  title: "Migrate sync jobs to resilient worker pipeline",
  description: "Refactor cron jobs into retryable worker queue with failure dashboards.",
  work_type: :closed_scope,
  priority: :high,
  status: :blocked,
  estimated_hours: 80,
  decided_hours: 95,
  start_date: integration_project.start_date,
  deadline: integration_project.deadline
)
integration_ticket.save!

quality_ticket = Ticket.find_or_initialize_by(project: client_project, ticket_number: "CP-188")
quality_ticket.assign_attributes(
  title: "Accessibility quality pass",
  description: "Improve WCAG conformance for nav, forms, and error messaging.",
  work_type: :closed_scope,
  priority: :medium,
  status: :completed,
  estimated_hours: 42,
  decided_hours: 40,
  start_date: client_project.start_date,
  deadline: client_project.deadline
)
quality_ticket.save!

def upsert_time_entry(user:, project:, ticket:, entry_date:, hours:, notes:)
  entry = TimeEntry.find_or_initialize_by(
    user: user,
    project: project,
    ticket: ticket,
    entry_date: entry_date
  )
  entry.hours = hours
  entry.notes = notes
  entry.save!
end

month_starts = (0..5).map { |offset| offset.months.ago.to_date.beginning_of_month }.uniq.sort
month_starts.each_with_index do |month_start, month_index|
  month_end = month_start.end_of_month
  [3, 10, 17, 24].map { |day| month_start.change(day: [day, month_end.day].min) }.each_with_index do |entry_date, day_index|
    upsert_time_entry(
      user: developer_one,
      project: client_project,
      ticket: portal_ticket,
      entry_date: entry_date,
      hours: [2.5, 3.0, 3.5, 4.0][day_index],
      notes: "Portal optimization sprint (month #{month_index + 1})"
    )

    upsert_time_entry(
      user: developer_two,
      project: integration_project,
      ticket: integration_ticket,
      entry_date: entry_date,
      hours: [1.5, 2.0, 2.5, 3.0][day_index],
      notes: "Migration and retry pipeline work (month #{month_index + 1})"
    )
  end
end

current_week_days = (current_schedule.week_start_date..current_schedule.week_end_date).to_a.first(5)
current_week_days.each_with_index do |entry_date, index|
  upsert_time_entry(
    user: developer_one,
    project: scheduled_project,
    ticket: scheduled_ticket,
    entry_date: entry_date,
    hours: [2.0, 2.5, 2.0, 2.5, 2.0][index],
    notes: "Scheduled delivery sprint execution"
  )
end

upsert_time_entry(
  user: team_lead,
  project: client_project,
  ticket: quality_ticket,
  entry_date: Date.current.prev_week.beginning_of_week(:monday) + 2.days,
  hours: 1.5,
  notes: "Review and QA sign-off"
)

puts "Seeded DEVTRACK defaults + expanded analytics demo data."
puts "Admin login: admin@devtrack.local / Password123!"
# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
