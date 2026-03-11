require "rails_helper"

RSpec.describe SlackNotification, type: :model do
  it "stores payload as hash" do
    notification = build(:slack_notification)
    expect(notification.payload).to be_a(Hash)
  end
end
