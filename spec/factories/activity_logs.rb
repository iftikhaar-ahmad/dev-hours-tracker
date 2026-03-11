FactoryBot.define do
  factory :activity_log do
    association :user
    action { "time_entry_created" }
    entity_type { "TimeEntry" }
    entity_id { 1 }
    metadata { { hours: 4 } }
  end
end
