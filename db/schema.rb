# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_03_12_131500) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "activity_logs", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "action", null: false
    t.string "entity_type", null: false
    t.bigint "entity_id", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_activity_logs_on_action"
    t.index ["entity_type", "entity_id"], name: "index_activity_logs_on_entity_type_and_entity_id"
    t.index ["user_id"], name: "index_activity_logs_on_user_id"
  end

  create_table "monthly_reports", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "month", null: false
    t.integer "year", null: false
    t.decimal "total_hours", precision: 8, scale: 2, default: "0.0", null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_monthly_reports_on_status"
    t.index ["user_id", "month", "year"], name: "index_monthly_reports_on_user_id_and_month_and_year", unique: true
    t.index ["user_id"], name: "index_monthly_reports_on_user_id"
  end

  create_table "project_memberships", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "project_id", null: false
    t.integer "allocation_percentage", default: 100, null: false
    t.integer "role", default: 0, null: false
    t.date "joined_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_project_memberships_on_project_id"
    t.index ["role"], name: "index_project_memberships_on_role"
    t.index ["user_id", "project_id"], name: "index_project_memberships_on_user_id_and_project_id", unique: true
    t.index ["user_id"], name: "index_project_memberships_on_user_id"
  end

  create_table "project_schedules", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.date "week_start_date", null: false
    t.date "week_end_date", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "allocated_hours", precision: 6, scale: 2, default: "40.0", null: false
    t.index ["project_id", "week_start_date"], name: "index_project_schedules_on_project_id_and_week_start_date", unique: true
    t.index ["project_id"], name: "index_project_schedules_on_project_id"
    t.index ["week_end_date"], name: "index_project_schedules_on_week_end_date"
  end

  create_table "projects", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.integer "project_type", null: false
    t.date "start_date"
    t.date "deadline"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "decided_hours", precision: 8, scale: 2
    t.index ["deadline"], name: "index_projects_on_deadline"
    t.index ["project_type"], name: "index_projects_on_project_type"
    t.index ["start_date"], name: "index_projects_on_start_date"
    t.index ["status"], name: "index_projects_on_status"
  end

  create_table "slack_notifications", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "notification_type", null: false
    t.datetime "sent_at"
    t.jsonb "payload", default: {}, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["notification_type"], name: "index_slack_notifications_on_notification_type"
    t.index ["sent_at"], name: "index_slack_notifications_on_sent_at"
    t.index ["status"], name: "index_slack_notifications_on_status"
    t.index ["user_id"], name: "index_slack_notifications_on_user_id"
  end

  create_table "tickets", force: :cascade do |t|
    t.bigint "project_id", null: false
    t.string "ticket_number", null: false
    t.string "title", null: false
    t.text "description"
    t.decimal "estimated_hours", precision: 6, scale: 2
    t.integer "priority", default: 1, null: false
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "work_type", default: 1, null: false
    t.bigint "project_schedule_id"
    t.date "start_date"
    t.date "deadline"
    t.decimal "decided_hours", precision: 8, scale: 2
    t.index ["deadline"], name: "index_tickets_on_deadline"
    t.index ["priority"], name: "index_tickets_on_priority"
    t.index ["project_id", "ticket_number"], name: "index_tickets_on_project_id_and_ticket_number", unique: true
    t.index ["project_id"], name: "index_tickets_on_project_id"
    t.index ["project_schedule_id"], name: "index_tickets_on_project_schedule_id"
    t.index ["status"], name: "index_tickets_on_status"
    t.index ["work_type"], name: "index_tickets_on_work_type"
  end

  create_table "time_entries", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "ticket_id", null: false
    t.bigint "project_id", null: false
    t.decimal "hours", precision: 5, scale: 2, null: false
    t.date "entry_date", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id", "entry_date"], name: "index_time_entries_on_project_id_and_entry_date"
    t.index ["project_id"], name: "index_time_entries_on_project_id"
    t.index ["ticket_id", "entry_date"], name: "index_time_entries_on_ticket_id_and_entry_date"
    t.index ["ticket_id"], name: "index_time_entries_on_ticket_id"
    t.index ["user_id", "entry_date"], name: "index_time_entries_on_user_id_and_entry_date"
    t.index ["user_id"], name: "index_time_entries_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "name", null: false
    t.integer "role", default: 3, null: false
    t.string "slack_id"
    t.string "timezone", default: "UTC", null: false
    t.string "avatar_url"
    t.bigint "team_lead_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["role"], name: "index_users_on_role"
    t.index ["team_lead_id"], name: "index_users_on_team_lead_id"
  end

  add_foreign_key "activity_logs", "users"
  add_foreign_key "monthly_reports", "users"
  add_foreign_key "project_memberships", "projects"
  add_foreign_key "project_memberships", "users"
  add_foreign_key "project_schedules", "projects"
  add_foreign_key "slack_notifications", "users"
  add_foreign_key "tickets", "project_schedules"
  add_foreign_key "tickets", "projects"
  add_foreign_key "time_entries", "projects"
  add_foreign_key "time_entries", "tickets"
  add_foreign_key "time_entries", "users"
  add_foreign_key "users", "users", column: "team_lead_id"
end
