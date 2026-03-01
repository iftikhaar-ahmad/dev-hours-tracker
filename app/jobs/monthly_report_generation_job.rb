class MonthlyReportGenerationJob < ApplicationJob
  queue_as :default

  def perform(user_id, month, year)
    Reports::GenerateMonthlyReport.call(user: User.find(user_id), month:, year:)
  end
end
