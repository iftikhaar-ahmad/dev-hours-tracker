class CreateProjects < ActiveRecord::Migration[8.0]
  def change
    create_table :projects do |t|
      t.string :name, null: false
      t.text :description
      t.integer :project_type, null: false
      t.date :start_date
      t.date :deadline
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :projects, :project_type
    add_index :projects, :status
    add_index :projects, :start_date
    add_index :projects, :deadline
  end
end
