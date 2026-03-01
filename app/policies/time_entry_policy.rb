class TimeEntryPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner? || manager? || team_lead_of_owner?
  end

  def create?
    user.developer? || manager?
  end

  def update?
    owner? || manager?
  end

  def destroy?
    owner? || manager?
  end

  def calendar?
    index?
  end

  class Scope < Scope
    def resolve
      return scope.all if user.admin? || user.project_manager?

      if user.team_lead?
        team_ids = user.developers.select(:id)
        return scope.where(user_id: team_ids)
      end

      scope.where(user_id: user.id)
    end
  end

  private

  def owner?
    record.user_id == user.id
  end

  def manager?
    user.admin? || user.project_manager?
  end

  def team_lead_of_owner?
    user.team_lead? && record.user.team_lead_id == user.id
  end
end
