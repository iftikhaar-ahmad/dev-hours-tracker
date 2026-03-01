class MonthlyReport < ApplicationRecord
  enum :status, { draft: 0 }, default: :draft

  belongs_to :user

  validates :month, inclusion: { in: 1..12 }
  validates :year, inclusion: { in: 2020..2100 }
  validates :total_hours, numericality: { greater_than_or_equal_to: 0 }
  validates :user_id, uniqueness: { scope: [:month, :year] }

  def period_start
    Date.new(year, month, 1)
  end

  def period_end
    period_start.end_of_month
  end
end
