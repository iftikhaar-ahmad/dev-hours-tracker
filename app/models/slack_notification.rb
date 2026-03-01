class SlackNotification < ApplicationRecord
  enum :notification_type, { missing_report_reminder: 0 }
  enum :status, { pending: 0, sent: 1, failed: 2 }, default: :pending

  belongs_to :user

  validates :notification_type, :status, presence: true
end
