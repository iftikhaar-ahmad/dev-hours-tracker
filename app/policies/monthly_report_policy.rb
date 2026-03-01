class MonthlyReportPolicy < ApplicationPolicy
  def index?
    true
  end

  def show?
    owner? || manager? || team_lead_of_owner?
  end

  def create?
    owner? || manager? || team_lead_of_owner?
  end

  def update?
    false
  end

  def destroy?
    owner? || manager? || team_lead_of_owner?
  end

  class Scope < Scope
    def resolve
      return scope.all if user.admin? || user.project_manager?

      if user.team_lead?
        team_ids = user.developers.select(:id)
        return scope.where(user_id: team_ids).or(scope.where(user_id: user.id))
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
