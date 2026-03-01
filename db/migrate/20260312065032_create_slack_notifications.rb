class CreateSlackNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :slack_notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :notification_type, null: false
      t.datetime :sent_at
      t.jsonb :payload, null: false, default: {}
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :slack_notifications, :notification_type
    add_index :slack_notifications, :status
    add_index :slack_notifications, :sent_at
  end
end
