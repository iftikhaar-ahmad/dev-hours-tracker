class ProjectSchedule < ApplicationRecord
  belongs_to :project
  has_many :tickets, dependent: :nullify

  validates :week_start_date, :week_end_date, presence: true
  validates :allocated_hours, numericality: { greater_than: 0 }
  validates :week_end_date, comparison: { greater_than_or_equal_to: :week_start_date }
  validates :week_start_date, uniqueness: { scope: :project_id }
  validate :project_must_be_scheduled

  private

  def project_must_be_scheduled
    return if project.blank? || project.scheduled?

    errors.add(:project, "must be a scheduled project")
  end
end
