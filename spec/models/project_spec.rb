require "rails_helper"

RSpec.describe Project, type: :model do
  it "is valid as scheduled project without date window" do
    project = build(:project, start_date: nil, deadline: nil)
    expect(project).to be_valid
  end

  it "requires date window for closed_scope" do
    project = build(:project, :closed_scope, deadline: nil)
    expect(project).not_to be_valid
  end
end
