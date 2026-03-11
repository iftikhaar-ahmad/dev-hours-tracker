require "rails_helper"

RSpec.describe "AuthPages", type: :request do
  it "renders login page with recovery and registration links" do
    get new_user_session_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Welcome Back")
    expect(response.body).to include(new_user_password_path)
    expect(response.body).to include(new_user_registration_path)
  end

  it "renders forgot password page" do
    get new_user_password_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Reset Password")
  end

  it "renders registration page" do
    get new_user_registration_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Create Account")
  end
end
