class ActivityLog < ApplicationRecord
  belongs_to :user

  validates :action, :entity_type, :entity_id, presence: true
end
