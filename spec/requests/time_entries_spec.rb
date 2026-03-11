require "rails_helper"

RSpec.describe "TimeEntries", type: :request do
  it "creates a valid time entry for assigned developer" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: user, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)

    sign_in user

    expect {
      post time_entries_path, params: {
        time_entry: {
          project_id: project.id,
          ticket_id: ticket.id,
          entry_date: Date.current,
          hours: 4,
          notes: "worked"
        }
      }
    }.to change(TimeEntry, :count).by(1)
  end

  it "allows owners to delete their time entry" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: user, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    entry = create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current)
    sign_in user

    expect {
      delete time_entry_path(entry)
    }.to change(TimeEntry, :count).by(-1)
  end

  it "renders time entry show page for owner" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: user, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    entry = create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current)
    sign_in user

    get time_entry_path(entry)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Time Entry")
  end

  it "allows managers to log hours without project membership" do
    manager = create(:user, :project_manager)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    sign_in manager

    expect {
      post time_entries_path, params: {
        time_entry: {
          project_id: project.id,
          ticket_id: ticket.id,
          entry_date: Date.current,
          hours: 2,
          notes: "manager log"
        }
      }
    }.to change(TimeEntry, :count).by(1)
  end

  it "paginates time entries list to 12 per page" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: user, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    sign_in user

    old_entry = create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current - 40.days, notes: "old-entry")

    12.times do |idx|
      create(
        :time_entry,
        user: user,
        project: project,
        ticket: ticket,
        entry_date: Date.current - idx.days,
        notes: "recent-entry-#{idx + 1}"
      )
    end

    get time_entries_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Page 1 of 2")
    expect(response.body).to include("recent-entry-1")
    expect(response.body).not_to include(old_entry.notes)

    get time_entries_path(page: 2)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(old_entry.notes)
  end
end
