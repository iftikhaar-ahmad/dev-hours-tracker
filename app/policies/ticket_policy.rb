class TicketPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    manager? || assigned_to_project?
  end

  def create?
    manager?
  end

  def update?
    manager?
  end

  def destroy?
    manager?
  end

  class Scope < Scope
    def resolve
      return scope.all if user.admin? || user.project_manager? || user.team_lead?

      scope.joins(project: :project_memberships).where(project_memberships: { user_id: user.id }).distinct
    end
  end

  private

  def manager?
    user.admin? || user.project_manager?
  end

  def assigned_to_project?
    record.project.project_memberships.exists?(user_id: user.id)
  end
end
