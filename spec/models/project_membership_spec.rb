require "rails_helper"

RSpec.describe ProjectMembership, type: :model do
  it "validates allocation percentage bounds" do
    membership = build(:project_membership, allocation_percentage: 120)
    expect(membership).not_to be_valid
  end
end
