class CreateMonthlyReports < ActiveRecord::Migration[8.0]
  def change
    create_table :monthly_reports do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :month, null: false
      t.integer :year, null: false
      t.decimal :total_hours, precision: 8, scale: 2, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.datetime :submitted_at

      t.timestamps
    end

    add_index :monthly_reports, [:user_id, :month, :year], unique: true
    add_index :monthly_reports, :status
  end
end
