class ExtendSchedulingAndClosedScopeArchitecture < ActiveRecord::Migration[8.0]
  def change
    add_column :projects, :decided_hours, :decimal, precision: 8, scale: 2

    add_column :project_schedules, :allocated_hours, :decimal, precision: 6, scale: 2, null: false, default: 40

    add_column :tickets, :work_type, :integer, null: false, default: 1
    add_reference :tickets, :project_schedule, foreign_key: true
    add_column :tickets, :start_date, :date
    add_column :tickets, :deadline, :date
    add_column :tickets, :decided_hours, :decimal, precision: 8, scale: 2

    add_index :tickets, :work_type
    add_index :tickets, :deadline
  end
end
