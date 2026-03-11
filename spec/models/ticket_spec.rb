require "rails_helper"

RSpec.describe Ticket, type: :model do
  it "requires unique ticket number per project" do
    project = create(:project)
    create(:ticket, project: project, ticket_number: "DV-10")
    duplicate = build(:ticket, project: project, ticket_number: "DV-10")

    expect(duplicate).not_to be_valid
  end

  it "requires a schedule for scheduled-week ticket" do
    ticket = build(:ticket, work_type: :scheduled_week, project_schedule: nil)
    expect(ticket).not_to be_valid
  end

  it "allows closed-scope ticket inside scheduled project when ticket deadline is set" do
    project = create(:project)
    ticket = build(:ticket, project: project, work_type: :closed_scope, deadline: Date.current.end_of_month)
    expect(ticket).to be_valid
  end
end
