FactoryBot.define do
  factory :project do
    sequence(:name) { |n| "Project #{n}" }
    description { "Team delivery project" }
    project_type { :scheduled }
    status { :active }

    trait :closed_scope do
      project_type { :closed_scope }
      start_date { Date.current.beginning_of_month }
      deadline { Date.current.end_of_month }
    end
  end
end
