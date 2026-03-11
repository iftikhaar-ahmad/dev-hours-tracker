require "rails_helper"

RSpec.describe MonthlyReport, type: :model do
  it "enforces unique month and year per user" do
    user = create(:user)
    create(:monthly_report, user: user, month: 4, year: 2026)
    duplicate = build(:monthly_report, user: user, month: 4, year: 2026)

    expect(duplicate).not_to be_valid
  end
end
