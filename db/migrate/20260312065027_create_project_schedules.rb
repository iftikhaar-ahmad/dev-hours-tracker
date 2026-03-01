class CreateProjectSchedules < ActiveRecord::Migration[8.0]
  def change
    create_table :project_schedules do |t|
      t.references :project, null: false, foreign_key: true
      t.date :week_start_date, null: false
      t.date :week_end_date, null: false

      t.timestamps
    end

    add_index :project_schedules, [:project_id, :week_start_date], unique: true
    add_index :project_schedules, :week_end_date
  end
end
