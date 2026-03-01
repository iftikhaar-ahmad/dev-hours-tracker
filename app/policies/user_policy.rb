class UserPolicy < ApplicationPolicy
  def update?
    user.id == record.id || user.admin?
  end
end
