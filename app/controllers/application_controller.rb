class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!

  allow_browser versions: :modern

  rescue_from Pundit::NotAuthorizedError, with: :handle_not_authorized

  private

  def handle_not_authorized
    redirect_back fallback_location: root_path, alert: "You are not allowed to perform this action."
  end
end
