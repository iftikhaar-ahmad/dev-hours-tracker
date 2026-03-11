require "rails_helper"

RSpec.describe "Tickets", type: :request do
  it "allows managers to delete tickets without logged time" do
    user = create(:user, :project_manager)
    ticket = create(:ticket)
    sign_in user

    expect {
      delete ticket_path(ticket)
    }.to change(Ticket, :count).by(-1)
  end

  it "paginates tickets list to 12 per page" do
    user = create(:user, :project_manager)
    project = create(:project)
    sign_in user

    old_ticket = create(:ticket, project: project, ticket_number: "OLD-TICKET")
    old_ticket.update_column(:updated_at, 2.months.ago)

    12.times do |idx|
      create(:ticket, project: project, ticket_number: "NEW-#{idx + 1}")
    end

    get tickets_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Page 1 of 2")
    expect(response.body).to include("NEW-1")
    expect(response.body).not_to include("OLD-TICKET")

    get tickets_path(page: 2)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("OLD-TICKET")
  end

  it "allows assigned developer to view ticket show" do
    user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: user, project: project)
    sign_in user

    get ticket_path(ticket)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(ticket.ticket_number)
  end

  it "blocks developer from updating ticket" do
    project = create(:project)
    ticket = create(:ticket, project: project, title: "Original Title")
    developer = create(:user)
    create(:project_membership, user: developer, project: project)
    sign_in developer

    patch ticket_path(ticket), params: { ticket: { title: "Injected Title" } }

    expect(response).to redirect_to(root_path)
    expect(ticket.reload.title).to eq("Original Title")
  end

  it "blocks developer from deleting ticket" do
    project = create(:project)
    ticket = create(:ticket, project: project)
    developer = create(:user)
    create(:project_membership, user: developer, project: project)
    sign_in developer

    expect {
      delete ticket_path(ticket)
    }.not_to change(Ticket, :count)

    expect(response).to redirect_to(root_path)
  end
end
