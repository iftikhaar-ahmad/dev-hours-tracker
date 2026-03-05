class Api::V1::TimeEntriesController < Api::V1::BaseController
  def index
    entries = policy_scope(TimeEntry).includes(:user, :project, :ticket)
    render json: entries.as_json(include: [:user, :project, :ticket])
  end

  def show
    entry = TimeEntry.find(params[:id])
    authorize entry
    render json: entry.as_json(include: [:project, :ticket])
  end

  def create
    entry = current_user.time_entries.new(time_entry_params)
    authorize entry

    if entry.save
      render json: entry, status: :created
    else
      render json: { errors: entry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    entry = TimeEntry.find(params[:id])
    authorize entry

    if entry.update(time_entry_params)
      render json: entry
    else
      render json: { errors: entry.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    entry = TimeEntry.find(params[:id])
    authorize entry

    entry.destroy!
    head :no_content
  end

  private

  def time_entry_params
    params.require(:time_entry).permit(:project_id, :ticket_id, :hours, :entry_date, :notes)
  end
end
