class SettingsController < ApplicationController
  before_action :set_user
  before_action :set_timezones

  def show
    authorize @user, :update?
  end

  def update
    authorize @user, :update?

    if @user.update(normalized_settings_params)
      redirect_to settings_path, notice: "Settings updated."
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = current_user
  end

  def set_timezones
    @timezone_options = User::TIMEZONE_NAMES
  end

  def settings_params
    params.require(:user).permit(:name, :timezone, :slack_id, :avatar_url)
  end

  def normalized_settings_params
    attrs = settings_params.to_h
    attrs["slack_id"] = attrs["slack_id"].to_s.sub(/\A@/, "").strip.presence
    attrs["avatar_url"] = attrs["avatar_url"].to_s.strip.presence
    attrs
  end
end
