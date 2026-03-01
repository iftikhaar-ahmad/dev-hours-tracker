class MissingReportReminderJob < ApplicationJob
  queue_as :default

  def perform(month = Date.current.prev_month.month, year = Date.current.prev_month.year)
    User.developer.find_each do |developer|
      next if MonthlyReport.exists?(user: developer, month:, year:)

      SlackNotificationJob.perform_later(developer.id, :missing_report_reminder)
    end
  end
end
