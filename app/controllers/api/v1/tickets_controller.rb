class Api::V1::TicketsController < Api::V1::BaseController
  def index
    tickets = policy_scope(Ticket).includes(:project, :project_schedule)
    render json: tickets.as_json(include: [:project, :project_schedule])
  end

  def show
    ticket = Ticket.find(params[:id])
    authorize ticket
    render json: ticket.as_json(include: [:project, :project_schedule, :time_entries])
  end

  def create
    ticket = Ticket.new(ticket_params)
    authorize ticket

    if ticket.save
      render json: ticket, status: :created
    else
      render json: { errors: ticket.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    ticket = Ticket.find(params[:id])
    authorize ticket

    if ticket.update(ticket_params)
      render json: ticket
    else
      render json: { errors: ticket.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    ticket = Ticket.find(params[:id])
    authorize ticket

    ticket.destroy!
    head :no_content
  rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::DeleteRestrictionError
    render json: { errors: ["Cannot delete ticket with linked time entries."] }, status: :unprocessable_entity
  end

  private

  def ticket_params
    params.require(:ticket).permit(
      :project_id,
      :project_schedule_id,
      :work_type,
      :ticket_number,
      :title,
      :description,
      :estimated_hours,
      :decided_hours,
      :start_date,
      :deadline,
      :priority,
      :status
    )
  end
end
