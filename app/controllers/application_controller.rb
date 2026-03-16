class ApplicationController < ActionController::Base
  include Pundit::Authorization

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  allow_browser versions: :modern

  rescue_from Pundit::NotAuthorizedError, with: :handle_not_authorized

  private

  def handle_not_authorized
    redirect_back fallback_location: root_path, alert: "You are not allowed to perform this action."
  end

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :timezone])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :timezone, :avatar_url, :slack_id])
  end
end
