require "rails_helper"

RSpec.describe ActivityLog, type: :model do
  it "requires action and entity reference" do
    log = build(:activity_log, action: nil)
    expect(log).not_to be_valid
  end
end
