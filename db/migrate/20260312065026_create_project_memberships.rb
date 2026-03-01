class CreateProjectMemberships < ActiveRecord::Migration[8.0]
  def change
    create_table :project_memberships do |t|
      t.references :user, null: false, foreign_key: true
      t.references :project, null: false, foreign_key: true
      t.integer :allocation_percentage, null: false, default: 100
      t.integer :role, null: false, default: 0
      t.date :joined_at, null: false

      t.timestamps
    end

    add_index :project_memberships, [:user_id, :project_id], unique: true
    add_index :project_memberships, :role
  end
end
