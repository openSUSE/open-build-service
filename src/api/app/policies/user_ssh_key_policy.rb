# SSH keys are full account credentials, so unlike tokens they can
# only be managed by their owner, not by admins on behalf of a user.
class UserSshKeyPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(user: user)
    end
  end

  def index?
    record.owned_by?(user)
  end

  def create?
    record.owned_by?(user)
  end

  def update?
    create?
  end

  def destroy?
    create?
  end
end
