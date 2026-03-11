require "rails_helper"

RSpec.describe Reports::GenerateMonthlyReport do
  it "aggregates monthly hours" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, project: project, user: user)
    create(:project_schedule, project: project, week_start_date: Date.new(2026, 4, 1).beginning_of_week, week_end_date: Date.new(2026, 4, 1).end_of_week)
    create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.new(2026, 4, 1), hours: 3)
    create(:time_entry, user: user, project: project, ticket: ticket, entry_date: Date.new(2026, 4, 2), hours: 5)

    report = described_class.call(user: user, month: 4, year: 2026)

    expect(report.total_hours).to eq(8)
    expect(report).to be_draft
  end
end
