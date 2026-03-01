class User < ApplicationRecord
  TIMEZONE_NAMES = ActiveSupport::TimeZone.all.map(&:name).freeze

  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { admin: 0, project_manager: 1, team_lead: 2, developer: 3 }, default: :developer

  has_many :project_memberships, dependent: :destroy
  has_many :projects, through: :project_memberships
  has_many :time_entries, dependent: :destroy
  has_many :monthly_reports, dependent: :destroy
  has_many :slack_notifications, dependent: :destroy
  has_many :activity_logs, dependent: :destroy

  belongs_to :team_lead, class_name: "User", optional: true
  has_many :developers, class_name: "User", foreign_key: :team_lead_id, inverse_of: :team_lead, dependent: :nullify

  validates :name, presence: true
  validates :timezone, presence: true
  validates :timezone, inclusion: { in: TIMEZONE_NAMES }
  validates :slack_id, uniqueness: true, allow_blank: true
  validate :avatar_url_must_be_http_url

  def manager?
    admin? || project_manager?
  end

  private

  def avatar_url_must_be_http_url
    return if avatar_url.blank?

    uri = URI.parse(avatar_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present?

    errors.add(:avatar_url, "must be a valid http or https URL")
  rescue URI::InvalidURIError
    errors.add(:avatar_url, "must be a valid http or https URL")
  end
end
