# DEVTRACK Architecture

## System Overview
DEVTRACK is a Rails 8 SaaS for developer time tracking across scheduled and closed-scope projects.

### Core stack
- Rails 8, PostgreSQL, Solid Queue, Solid Cache
- Hotwire (Turbo + Stimulus), TailwindCSS
- Devise for authentication
- Pundit for RBAC authorization
- Chartkick + Chart.js for analytics visualizations
- RSpec + FactoryBot test suite

## Domain Model
- `User` with roles: admin, project_manager, team_lead, developer
- `Project` with types: scheduled, closed_scope
- `ProjectMembership` for assignment + allocation
- `ProjectSchedule` for allowed weekly windows on scheduled projects
- `Ticket` for project issue tracking
- `TimeEntry` for daily logged hours
- `MonthlyReport` for monthly draft snapshots of worked hours
- `SlackNotification` for async Slack delivery state tracking
- `ActivityLog` for auditable events

## Business Rules
- Scheduled projects: time logging only inside scheduled weeks.
- Closed scope projects: time logging only between `start_date` and `deadline`.
- Developer must be assigned to project before logging time.
- Ticket must belong to selected project.
- Monthly reports aggregate all user entries in selected period.

## App Layers
- Models: validation + relations + rule enforcement
- Policies: RBAC and scoped query access
- Services:
  - `Reports::GenerateMonthlyReport`
  - `Slack::WebhookClient`
- Jobs:
  - `SlackNotificationJob`
  - `MonthlyReportGenerationJob`
  - `AnalyticsRefreshJob`
  - `MissingReportReminderJob`

## API Surface
REST JSON endpoints under `/api/v1`:
- `/projects`
- `/tickets`
- `/time_entries`
- `/monthly_reports`

## Performance and Reliability
- Indexes on high-cardinality lookups and status/date filters
- Eager loading in dashboard, report and analytics queries
- Background jobs for Slack + analytics + reminders
- Recurring production jobs configured in `config/recurring.yml`
