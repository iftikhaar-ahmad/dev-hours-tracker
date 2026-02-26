# DEVTRACK - Developer Hours Tracking System

Production-style SaaS Rails application for teams where developers track ticket hours across multiple projects and submit monthly reports for team lead approval.

## Features
- Role-based access control: Admin, Project Manager, Team Lead, Developer
- Scheduled project windows and closed-scope deadline windows
- Ticket-linked time tracking with validation against project rules
- Monthly report generation, submission, and review workflow
- Slack notification pipeline via background jobs
- Analytics dashboard for productivity and utilization
- REST API (`/api/v1`) for projects, tickets, entries, and reports
- Modern dashboard UI with Tailwind + Hotwire + Stimulus

## Tech Stack
- Ruby on Rails 8
- PostgreSQL
- Hotwire (Turbo + Stimulus)
- TailwindCSS + Chartkick
- Devise + Pundit
- Solid Queue / Cache / Cable
- RSpec + FactoryBot

## Local Setup
```bash
bundle install
yarn install
bin/rails db:create db:migrate db:seed
bin/dev
```

Login seed account:
- `admin@devtrack.local`
- `Password123!`

## Testing
```bash
bundle exec rspec spec/models spec/services
```

## Architecture and Deployment
- Architecture: `docs/ARCHITECTURE.md`
- Deployment: `docs/DEPLOYMENT.md`
