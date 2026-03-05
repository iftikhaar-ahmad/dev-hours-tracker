class Api::V1::MonthlyReportsController < Api::V1::BaseController
  def index
    reports = policy_scope(MonthlyReport).includes(:user)
    render json: reports.as_json(include: [:user])
  end

  def show
    report = MonthlyReport.find(params[:id])
    authorize report
    render json: report.as_json(include: [:user])
  end

  def create
    report = Reports::GenerateMonthlyReport.call(
      user: current_user,
      month: params[:month]&.to_i || Date.current.month,
      year: params[:year]&.to_i || Date.current.year
    )
    authorize report
    render json: report, status: :created
  end
end
