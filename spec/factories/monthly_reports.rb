FactoryBot.define do
  factory :monthly_report do
    association :user
    month { Date.current.month }
    year { Date.current.year }
    total_hours { 20.5 }
    status { :draft }
  end
end
