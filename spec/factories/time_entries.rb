FactoryBot.define do
  factory :time_entry do
    association :user
    association :project
    ticket { association(:ticket, project: project) }
    hours { 4.0 }
    entry_date { Date.current }
    notes { "Development work" }

    after(:build) do |entry|
      ProjectMembership.find_or_create_by!(user: entry.user, project: entry.project) do |membership|
        membership.joined_at = Date.current
        membership.allocation_percentage = 100
      end

      if entry.project.scheduled? && entry.project.project_schedules.empty?
        entry.project.project_schedules.build(week_start_date: entry.entry_date.beginning_of_week, week_end_date: entry.entry_date.end_of_week)
      end
    end
  end
end
