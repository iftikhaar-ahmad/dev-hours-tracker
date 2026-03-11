require "rails_helper"

RSpec.describe TimeEntry, type: :model do
  it "rejects entries outside schedule window" do
    project = create(:project)
    schedule = create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    ticket = create(:ticket, :scheduled_week, project: project, project_schedule: schedule)
    user = create(:user)
    create(:project_membership, project: project, user: user)

    entry = build(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current.next_week)

    expect(entry).not_to be_valid
  end

  it "rejects entries that exceed scheduled week allocation" do
    project = create(:project)
    schedule = create(:project_schedule, project: project, allocated_hours: 8)
    ticket = create(:ticket, :scheduled_week, project: project, project_schedule: schedule)
    user = create(:user)
    create(:project_membership, project: project, user: user)

    create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current.beginning_of_week, hours: 6)
    extra_entry = build(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.current.beginning_of_week + 1.day, hours: 4)

    expect(extra_entry).not_to be_valid
  end
end
