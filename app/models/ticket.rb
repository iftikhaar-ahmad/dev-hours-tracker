class Ticket < ApplicationRecord
  enum :work_type, { scheduled_week: 0, closed_scope: 1 }, default: :closed_scope
  enum :priority, { low: 0, medium: 1, high: 2, critical: 3 }, default: :medium
  enum :status, { todo: 0, in_progress: 1, blocked: 2, completed: 3 }, default: :todo

  belongs_to :project
  belongs_to :project_schedule, optional: true
  has_many :time_entries, dependent: :restrict_with_exception

  validates :ticket_number, :title, presence: true
  validates :ticket_number, uniqueness: { scope: :project_id }
  validates :estimated_hours, numericality: { greater_than_or_equal_to: 0 }, allow_nil: true
  validates :decided_hours, numericality: { greater_than: 0 }, allow_nil: true
  validates :deadline, comparison: { greater_than_or_equal_to: :start_date }, if: -> { start_date.present? && deadline.present? }
  validate :scheduled_week_ticket_requires_project_schedule
  validate :project_schedule_must_belong_to_project
  validate :closed_scope_ticket_requires_deadline_window

  def allowed_on?(date)
    if scheduled_week?
      return false if project_schedule.blank?

      (project_schedule.week_start_date..project_schedule.week_end_date).cover?(date)
    else
      window_end = deadline || project.deadline
      return false if window_end.blank?

      window_start = start_date || project.start_date || Date.new(2000, 1, 1)
      (window_start..window_end).cover?(date)
    end
  end

  private

  def scheduled_week_ticket_requires_project_schedule
    return unless scheduled_week?
    return if project_schedule.present?

    errors.add(:project_schedule, "must be selected for scheduled-week tickets")
  end

  def project_schedule_must_belong_to_project
    return if project_schedule.blank? || project.blank?
    return if project_schedule.project_id == project_id

    errors.add(:project_schedule, "must belong to selected project")
  end

  def closed_scope_ticket_requires_deadline_window
    return unless closed_scope?
    return if deadline.present? || project&.deadline.present?

    errors.add(:deadline, "is required for closed-scope tickets unless project has a deadline")
  end
end
