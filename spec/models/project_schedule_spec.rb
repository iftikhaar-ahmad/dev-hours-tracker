require "rails_helper"

RSpec.describe ProjectSchedule, type: :model do
  it "requires a scheduled project" do
    project = create(:project, :closed_scope)
    schedule = build(:project_schedule, project: project)

    expect(schedule).not_to be_valid
  end

  it "requires allocated hours" do
    schedule = build(:project_schedule, allocated_hours: 0)
    expect(schedule).not_to be_valid
  end
end
