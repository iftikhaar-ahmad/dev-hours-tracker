class CreateReportApprovals < ActiveRecord::Migration[8.0]
  def change
    create_table :report_approvals do |t|
      t.references :monthly_report, null: false, foreign_key: true
      t.references :approved_by, null: false, foreign_key: { to_table: :users }
      t.integer :status, null: false, default: 0
      t.text :feedback
      t.datetime :reviewed_at

      t.timestamps
    end

    add_index :report_approvals, [:monthly_report_id, :approved_by_id], unique: true, name: "idx_report_approvals_report_approver"
    add_index :report_approvals, :status
  end
end
