class ProjectMembership < ApplicationRecord
  enum :role, { contributor: 0, project_lead: 1 }, default: :contributor

  belongs_to :user
  belongs_to :project

  validates :allocation_percentage, inclusion: { in: 1..100 }
  validates :joined_at, presence: true
  validates :user_id, uniqueness: { scope: :project_id }
end
