class NormalizeSlackNotificationTypesToReminders < ActiveRecord::Migration[8.0]
  def up
    execute("UPDATE slack_notifications SET notification_type = 0")
  end

  def down
    # No-op: legacy notification types were intentionally removed.
  end
end
