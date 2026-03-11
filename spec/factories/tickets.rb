FactoryBot.define do
  factory :ticket do
    association :project
    sequence(:ticket_number) { |n| "DV-#{n}" }
    title { "Implement feature" }
    description { "Detailed ticket description" }
    work_type { :closed_scope }
    deadline { Date.current.end_of_year }
    estimated_hours { 8.0 }
    priority { :medium }
    status { :todo }

    trait :scheduled_week do
      work_type { :scheduled_week }

      after(:build) do |ticket|
        ticket.project_schedule ||= build(:project_schedule, project: ticket.project)
      end
    end
  end
end
