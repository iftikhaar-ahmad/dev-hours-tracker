require "rails_helper"

RSpec.describe "MonthlyReports", type: :request do
  it "allows manager to generate report for selected user" do
    manager = create(:user, :project_manager)
    target_user = create(:user, name: "Target Developer")
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: target_user, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    create(:time_entry, user: target_user, project: project, ticket: ticket, entry_date: Date.current.beginning_of_month + 1.day, hours: 3.5)
    create(:time_entry, user: target_user, project: project, ticket: ticket, entry_date: Date.current.beginning_of_month + 2.days, hours: 4.5)
    sign_in manager

    expect {
      post monthly_reports_path, params: { user_id: target_user.id, month: Date.current.month, year: Date.current.year }
    }.to change(MonthlyReport, :count).by(1)

    report = MonthlyReport.order(:id).last
    expect(report.user_id).to eq(target_user.id)
    expect(report.total_hours.to_f).to eq(8.0)
    expect(response).to redirect_to(monthly_report_path(report))
  end

  it "ignores unauthorized user_id override for developer and generates own report" do
    developer = create(:user)
    other_user = create(:user)
    project = create(:project)
    ticket = create(:ticket, project: project)
    create(:project_membership, user: developer, project: project)
    create(:project_schedule, project: project, week_start_date: Date.current.beginning_of_week, week_end_date: Date.current.end_of_week)
    create(:time_entry, user: developer, project: project, ticket: ticket, entry_date: Date.current.beginning_of_month + 3.days, hours: 2.0)
    sign_in developer

    expect {
      post monthly_reports_path, params: { user_id: other_user.id, month: Date.current.month, year: Date.current.year }
    }.to change(MonthlyReport, :count).by(1)

    report = MonthlyReport.order(:id).last
    expect(report.user_id).to eq(developer.id)
    expect(response).to redirect_to(monthly_report_path(report))
  end

  it "paginates monthly reports list to 12 per page" do
    manager = create(:user, :project_manager)
    sign_in manager

    old_user = create(:user, name: "Old Dev")
    old_report = create(:monthly_report, user: old_user, month: 1, year: Date.current.year)
    old_report.update_column(:updated_at, 2.months.ago)

    12.times do |idx|
      user = create(:user, name: "Recent Dev #{idx + 1}")
      create(:monthly_report, user: user, month: 2, year: Date.current.year)
    end

    get monthly_reports_path
    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Page 1 of 2")
    expect(response.body).to include("Recent Dev 1")
    expect(response.body).not_to include(monthly_report_path(old_report))

    get monthly_reports_path(page: 2)
    expect(response).to have_http_status(:ok)
    expect(response.body).to include(monthly_report_path(old_report))
  end

  it "blocks unrelated developer from viewing another user's report" do
    owner = create(:user)
    outsider = create(:user)
    report = create(:monthly_report, user: owner)
    sign_in outsider

    get monthly_report_path(report)

    expect(response).to redirect_to(root_path)
  end

  it "regenerates existing report back to draft status" do
    manager = create(:user, :project_manager)
    target_user = create(:user)
    report = create(:monthly_report, user: target_user, month: Date.current.month, year: Date.current.year, status: :draft)
    sign_in manager

    post monthly_reports_path, params: { user_id: target_user.id, month: Date.current.month, year: Date.current.year }

    expect(response).to redirect_to(monthly_report_path(report))
    expect(report.reload).to be_draft
  end

  it "allows owner to delete own monthly report" do
    owner = create(:user)
    report = create(:monthly_report, user: owner)
    sign_in owner

    expect {
      delete monthly_report_path(report)
    }.to change(MonthlyReport, :count).by(-1)

    expect(response).to redirect_to(monthly_reports_path)
  end

  it "allows manager to delete another user's report" do
    manager = create(:user, :project_manager)
    owner = create(:user)
    report = create(:monthly_report, user: owner)
    sign_in manager

    expect {
      delete monthly_report_path(report)
    }.to change(MonthlyReport, :count).by(-1)

    expect(response).to redirect_to(monthly_reports_path)
  end

  it "blocks unrelated developer from deleting another user's report" do
    owner = create(:user)
    outsider = create(:user)
    report = create(:monthly_report, user: owner)
    sign_in outsider

    expect {
      delete monthly_report_path(report)
    }.not_to change(MonthlyReport, :count)

    expect(response).to redirect_to(root_path)
  end

  it "shows delete action in index for report owner" do
    owner = create(:user)
    create(:monthly_report, user: owner)
    sign_in owner

    get monthly_reports_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Delete monthly report")
  end
end
