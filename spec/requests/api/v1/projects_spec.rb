require "rails_helper"

RSpec.describe "Api::V1::Projects", type: :request do
  it "returns json for authenticated manager" do
    sign_in create(:user, :project_manager)
    create(:project)

    get api_v1_projects_path(format: :json)

    expect(response).to have_http_status(:ok)
    expect(response.content_type).to include("application/json")
  end

  it "allows manager to delete a project" do
    sign_in create(:user, :project_manager)
    project = create(:project)

    expect {
      delete api_v1_project_path(project, format: :json)
    }.to change(Project, :count).by(-1)

    expect(response).to have_http_status(:no_content)
  end
end
