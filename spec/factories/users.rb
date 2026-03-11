FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "dev#{n}@example.com" }
    name { "Developer" }
    password { "Password123!" }
    timezone { "UTC" }
    role { :developer }

    trait :admin do
      role { :admin }
      name { "Admin" }
    end

    trait :project_manager do
      role { :project_manager }
    end

    trait :team_lead do
      role { :team_lead }
    end
  end
end
