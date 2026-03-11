require "rails_helper"

RSpec.describe User, type: :model do
  it "has a valid factory" do
    expect(build(:user)).to be_valid
  end

  it "defines role helpers" do
    user = build(:user, :admin)
    expect(user.admin?).to be(true)
    expect(user.manager?).to be(true)
  end

  it "rejects invalid timezone values" do
    user = build(:user, timezone: "Invalid/Timezone")
    expect(user).not_to be_valid
    expect(user.errors[:timezone]).to be_present
  end

  it "rejects invalid avatar_url format" do
    user = build(:user, avatar_url: "not-a-url")
    expect(user).not_to be_valid
    expect(user.errors[:avatar_url]).to include("must be a valid http or https URL")
  end
end
