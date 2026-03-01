class CreateTickets < ActiveRecord::Migration[8.0]
  def change
    create_table :tickets do |t|
      t.references :project, null: false, foreign_key: true
      t.string :ticket_number, null: false
      t.string :title, null: false
      t.text :description
      t.decimal :estimated_hours, precision: 6, scale: 2
      t.integer :priority, null: false, default: 1
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :tickets, [:project_id, :ticket_number], unique: true
    add_index :tickets, :status
    add_index :tickets, :priority
  end
end
