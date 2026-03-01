class PlanningCalendarPolicy < ApplicationPolicy
  def index?
    true
  end

  class Scope < Scope
    def resolve
      ProjectPolicy::Scope.new(user, Project).resolve
    end
  end
end
