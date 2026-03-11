FactoryBot.define do
  factory :slack_notification do
    association :user
    notification_type { :missing_report_reminder }
    sent_at { Time.current }
    payload { { channel: "team-leads" } }
    status { :sent }
  end
end
