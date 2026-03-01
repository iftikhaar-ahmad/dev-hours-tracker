class CreateActivityLogs < ActiveRecord::Migration[8.0]
  def change
    create_table :activity_logs do |t|
      t.references :user, null: false, foreign_key: true
      t.string :action, null: false
      t.string :entity_type, null: false
      t.bigint :entity_id, null: false
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :activity_logs, [:entity_type, :entity_id]
    add_index :activity_logs, :action
  end
end
