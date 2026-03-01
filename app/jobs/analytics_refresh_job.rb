class AnalyticsRefreshJob < ApplicationJob
  queue_as :default

  def perform
    Analytics::TeamProductivitySnapshot.call(user_scope: User.where(role: :developer))
  end
end
