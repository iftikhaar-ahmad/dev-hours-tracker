# DEVTRACK - Developer Hours Tracking System

DEVTRACK is a production-style Rails 8 SaaS application for engineering teams to manage project time tracking, ticket-level effort visibility, and monthly draft reporting.

## Key Features
- Role-based access control with `Pundit` (Admin, Project Manager, Team Lead, Developer)
- Rule-driven time logging across scheduled and closed-scope project models
- Ticket-linked time entry validation (project membership, schedule/deadline constraints)
- Monthly draft report generation with copy-ready summary text for Slack/manual sharing
- Project-wise and ticket-wise breakdowns with searchable report drilldowns
- Dashboard + analytics surfaces for utilization and trend visibility
- Pagination and filter/sort workflows across high-growth index pages
- REST API (`/api/v1`) for projects, tickets, time entries, and monthly reports

## Tech Stack
- Ruby on Rails 8
- PostgreSQL
- Hotwire (Turbo + Stimulus)
- TailwindCSS + Chartkick
- Devise + Pundit
- Solid Queue / Solid Cache / Solid Cable
- RSpec + FactoryBot

## Local Setup
```bash
bundle install
yarn install
bin/rails db:create db:migrate db:seed
bin/dev
```

Seed login account:
- Email: `admin@devtrack.local`
- Password: `Password123!`

## Run Tests
```bash
bundle exec rspec
```

## Architecture Notes
- Architecture overview: `docs/ARCHITECTURE.md`

## CV Highlights (Ready to Reuse)
- Built a full-stack Rails 8 SaaS time-tracking platform with RBAC, policy-scoped data access, and production-style architecture.
- Designed and implemented rule-based work logging for scheduled and deadline-driven projects, reducing invalid time-entry scenarios through domain validations.
- Delivered a modern, responsive UX with Hotwire + Stimulus + Tailwind, including dashboard analytics, planner calendar, and scalable monthly reporting workflows.
- Added broad automated test coverage (request, model, policy, and service specs) to improve release confidence for authorization and business-critical flows.
