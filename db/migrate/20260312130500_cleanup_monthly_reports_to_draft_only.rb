class CleanupMonthlyReportsToDraftOnly < ActiveRecord::Migration[8.0]
  def up
    execute("UPDATE monthly_reports SET status = 0 WHERE status <> 0")

    remove_column :monthly_reports, :submitted_at, :datetime if column_exists?(:monthly_reports, :submitted_at)

    drop_table :report_approvals if table_exists?(:report_approvals)
  end

  def down
    create_table :report_approvals do |t|
      t.references :monthly_report, null: false, foreign_key: true
      t.references :approved_by, null: false, foreign_key: { to_table: :users }
      t.integer :status, null: false, default: 0
      t.text :feedback
      t.datetime :reviewed_at
      t.timestamps
    end unless table_exists?(:report_approvals)

    unless index_exists?(:report_approvals, [:monthly_report_id, :approved_by_id], name: "idx_report_approvals_report_approver")
      add_index :report_approvals, [:monthly_report_id, :approved_by_id], unique: true, name: "idx_report_approvals_report_approver"
    end
    add_index :report_approvals, :status unless index_exists?(:report_approvals, :status)

    add_column :monthly_reports, :submitted_at, :datetime unless column_exists?(:monthly_reports, :submitted_at)
  end
end
