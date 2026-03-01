class Project < ApplicationRecord
  enum :project_type, { scheduled: 0, closed_scope: 1 }
  enum :status, { active: 0, paused: 1, archived: 2, completed: 3 }, default: :active

  has_many :project_memberships, dependent: :destroy
  has_many :users, through: :project_memberships
  has_many :project_schedules, dependent: :destroy
  has_many :tickets, dependent: :destroy
  has_many :time_entries, dependent: :destroy

  validates :name, :project_type, :status, presence: true
  validates :deadline, comparison: { greater_than_or_equal_to: :start_date }, if: -> { closed_scope? && start_date.present? && deadline.present? }
  validates :deadline, presence: true, if: :closed_scope?
  validates :decided_hours, numericality: { greater_than: 0 }, allow_nil: true
  validate :scheduled_projects_do_not_use_deadline_window

  def includes_date?(date)
    if scheduled?
      project_schedules.where("week_start_date <= ? AND week_end_date >= ?", date, date).exists?
    else
      return false if deadline.blank?

      effective_start = start_date || Date.new(2000, 1, 1)
      (effective_start..deadline).cover?(date)
    end
  end

  private

  def scheduled_projects_do_not_use_deadline_window
    return unless scheduled?
    return if start_date.blank? && deadline.blank?

    errors.add(:base, "Scheduled projects should be constrained by project schedules, not start/deadline fields")
  end
end
