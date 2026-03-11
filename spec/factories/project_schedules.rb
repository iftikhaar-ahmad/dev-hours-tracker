FactoryBot.define do
  factory :project_schedule do
    association :project
    week_start_date { Date.current.beginning_of_week }
    week_end_date { Date.current.end_of_week }
    allocated_hours { 40 }
  end
end
