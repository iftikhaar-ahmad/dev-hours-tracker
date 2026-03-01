class AnalyticsPolicy < Struct.new(:user, :record)
  def index?
    user.admin? || user.project_manager? || user.team_lead?
  end
end
