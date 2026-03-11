FactoryBot.define do
  factory :project_membership do
    association :user
    association :project
    allocation_percentage { 100 }
    role { :contributor }
    joined_at { Date.current }
  end
end
