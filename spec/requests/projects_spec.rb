require "rails_helper"

RSpec.describe "Projects", type: :request do
  it "allows developers to view project index" do
    user = create(:user)
    sign_in user

    get projects_path

    expect(response).to have_http_status(:ok)
  end

  it "allows managers to create projects" do
    user = create(:user, :project_manager)
    sign_in user

    expect {
      post projects_path, params: { project: { name: "New Project", description: "desc", project_type: "scheduled", status: "active" } }
    }.to change(Project, :count).by(1)
  end

  it "ignores date window fields for scheduled projects" do
    user = create(:user, :project_manager)
    sign_in user

    post projects_path, params: {
      project: {
        name: "Ecoaching",
        description: "asdf",
        project_type: "scheduled",
        start_date: "2026-03-09",
        deadline: "2026-03-13",
        status: "active"
      }
    }

    project = Project.order(:id).last
    expect(response).to redirect_to(project_path(project))
    expect(project.start_date).to be_nil
    expect(project.deadline).to be_nil
  end

  it "allows managers to delete projects" do
    user = create(:user, :project_manager)
    project = create(:project)
    sign_in user

    expect {
      delete project_path(project)
    }.to change(Project, :count).by(-1)
  end

  it "blocks developer from creating projects" do
    user = create(:user)
    sign_in user

    expect {
      post projects_path, params: { project: { name: "Blocked Project", description: "desc", project_type: "scheduled", status: "active" } }
    }.not_to change(Project, :count)

    expect(response).to redirect_to(root_path)
  end

  it "blocks developer from updating projects" do
    project = create(:project, name: "Original Name")
    developer = create(:user)
    create(:project_membership, user: developer, project: project)
    sign_in developer

    patch project_path(project), params: { project: { name: "Hacked Name" } }

    expect(response).to redirect_to(root_path)
    expect(project.reload.name).to eq("Original Name")
  end

  it "blocks developer from deleting projects" do
    project = create(:project)
    developer = create(:user)
    create(:project_membership, user: developer, project: project)
    sign_in developer

    expect {
      delete project_path(project)
    }.not_to change(Project, :count)

    expect(response).to redirect_to(root_path)
  end

  it "gracefully blocks deleting project with linked time entries" do
    user = create(:user, :project_manager)
    project = create(:project)
    ticket = create(:ticket, project: project)
    developer = create(:user)
    create(:project_membership, user: developer, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    create(:time_entry, user: developer, project: project, ticket: ticket, entry_date: Date.current)
    sign_in user

    expect {
      delete project_path(project)
    }.not_to change(Project, :count)

    expect(response).to redirect_to(project_path(project))
    follow_redirect!
    expect(response.body).to include("Cannot delete project with linked time entries")
  end

  it "paginates projects list to 12 per page" do
    user = create(:user, :project_manager)
    sign_in user

    old_project = create(:project, name: "Old Project")
    old_project.update_column(:updated_at, 2.months.ago)

    12.times do |idx|
      create(:project, name: "Recent Project #{idx + 1}")
    end

    get projects_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Page 1 of 2")
    expect(response.body).to include("Recent Project 1")
    expect(response.body).not_to include("Old Project")

    get projects_path(page: 2)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Old Project")
  end
end
