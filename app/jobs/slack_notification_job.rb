class SlackNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id, notification_type, report_id = nil)
    user = User.find(user_id)
    report = MonthlyReport.find_by(id: report_id)
    notification = SlackNotification.create!(user:, notification_type:, status: :pending, payload: notification_payload(user, report))

    sent = Slack::WebhookClient.new.notify(
      text: slack_text(user, report, notification_type),
      blocks: slack_blocks(user, report)
    )

    notification.update!(status: sent ? :sent : :failed, sent_at: sent ? Time.current : nil)
  end

  private

  def slack_text(user, _report, _notification_type)
    "Reminder: monthly report is missing for #{Date::MONTHNAMES[Date.current.prev_month.month]} #{Date.current.prev_month.year}."
  end

  def slack_blocks(user, _report)
    [
      {
        type: "section",
        text: {
          type: "mrkdwn",
          text: "Hi *#{user.name}*, please submit your monthly report."
        }
      }
    ]
  end

  def notification_payload(user, report)
    {
      user_id: user.id,
      report_id: report&.id
    }
  end
end
