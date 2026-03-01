class ProjectPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    manager? || team_lead? || member?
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
      return scope.all if user.admin? || user.project_manager?

      scope.joins(:project_memberships).where(project_memberships: { user_id: user.id }).distinct
    end
  end

  private

  def manager?
    user.admin? || user.project_manager?
  end

  def team_lead?
    user.team_lead?
  end

  def member?
    record.project_memberships.exists?(user_id: user.id)
  end
end
