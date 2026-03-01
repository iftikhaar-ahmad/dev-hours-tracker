class TimeEntry < ApplicationRecord
  belongs_to :user
  belongs_to :ticket
  belongs_to :project

  validates :hours, numericality: { greater_than: 0, less_than_or_equal_to: 24 }
  validates :entry_date, presence: true
  validate :ticket_belongs_to_project
  validate :user_assigned_to_project
  validate :entry_date_must_be_within_allowed_window
  validate :scheduled_week_allocation_limit

  scope :for_month, ->(year, month) { where(entry_date: Date.new(year, month, 1)..Date.new(year, month, -1)) }

  private

  def ticket_belongs_to_project
    return if ticket.blank? || project.blank?
    return if ticket.project_id == project_id

    errors.add(:ticket, "must belong to selected project")
  end

  def user_assigned_to_project
    return if user.blank? || project.blank?
    return if user.manager?
    return if project.project_memberships.where(user_id: user_id).exists?

    errors.add(:user, "must be assigned to this project")
  end

  def entry_date_must_be_within_allowed_window
    return if project.blank? || ticket.blank? || entry_date.blank?
    return if ticket.allowed_on?(entry_date)

    errors.add(:entry_date, "is outside the allowed ticket/project logging window")
  end

  def scheduled_week_allocation_limit
    return if ticket.blank? || !ticket.scheduled_week? || ticket.project_schedule.blank?

    schedule = ticket.project_schedule
    week_range = schedule.week_start_date..schedule.week_end_date
    already_logged = TimeEntry.where(project_id: project_id, entry_date: week_range).where.not(id: id).sum(:hours)
    return if already_logged + hours.to_d <= schedule.allocated_hours

    errors.add(:hours, "exceeds allocated weekly hours for this scheduled week")
  end
end
