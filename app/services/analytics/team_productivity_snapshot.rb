module Analytics
  class TeamProductivitySnapshot
    def self.call(user_scope:)
      entries = TimeEntry.includes(:user, :project).where(user_id: user_scope.select(:id))

      {
        total_hours: entries.sum(:hours),
        hours_by_user: entries.joins(:user).group("users.name").sum(:hours),
        hours_by_project: entries.joins(:project).group("projects.name").sum(:hours)
      }
    end
  end
end
