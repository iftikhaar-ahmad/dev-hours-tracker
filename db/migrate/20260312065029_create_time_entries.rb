class CreateTimeEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :time_entries do |t|
      t.references :user, null: false, foreign_key: true
      t.references :ticket, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.decimal :hours, precision: 5, scale: 2, null: false
      t.date :entry_date, null: false
      t.text :notes

      t.timestamps
    end

    add_index :time_entries, [:user_id, :entry_date]
    add_index :time_entries, [:project_id, :entry_date]
    add_index :time_entries, [:ticket_id, :entry_date]
  end
end
