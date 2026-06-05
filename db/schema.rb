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

ActiveRecord::Schema[8.1].define(version: 2026_06_06_000300) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "check_results", force: :cascade do |t|
    t.datetime "checked_at", null: false
    t.datetime "created_at", null: false
    t.text "error_message"
    t.bigint "monitor_id", null: false
    t.integer "response_time_ms"
    t.string "status", null: false
    t.integer "status_code"
    t.datetime "updated_at", null: false
    t.index ["checked_at"], name: "index_check_results_on_checked_at"
    t.index ["monitor_id"], name: "index_check_results_on_monitor_id"
    t.index ["status"], name: "index_check_results_on_status"
  end

  create_table "incidents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "duration_seconds"
    t.bigint "monitor_id", null: false
    t.datetime "resolved_at"
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.index ["monitor_id", "resolved_at"], name: "index_incidents_on_monitor_id_and_resolved_at"
    t.index ["monitor_id"], name: "index_incidents_on_monitor_id"
    t.index ["started_at"], name: "index_incidents_on_started_at"
  end

  create_table "monitors", force: :cascade do |t|
    t.boolean "alert_on_failure", default: true, null: false
    t.integer "check_interval_minutes", default: 5, null: false
    t.datetime "created_at", null: false
    t.integer "expected_status", default: 200, null: false
    t.datetime "last_checked_at"
    t.datetime "last_failure_at"
    t.datetime "last_success_at"
    t.string "method", default: "GET", null: false
    t.string "name", null: false
    t.bigint "project_id", null: false
    t.text "request_body"
    t.jsonb "request_headers"
    t.string "status", default: "pending", null: false
    t.integer "timeout_seconds", default: 5, null: false
    t.datetime "updated_at", null: false
    t.string "url", null: false
    t.index ["project_id"], name: "index_monitors_on_project_id"
    t.index ["status"], name: "index_monitors_on_status"
  end

  create_table "projects", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name", null: false
    t.string "public_token"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["public_token"], name: "index_projects_on_public_token", unique: true
    t.index ["user_id"], name: "index_projects_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index "lower((email)::text)", name: "index_users_on_lower_email", unique: true
  end

  add_foreign_key "check_results", "monitors"
  add_foreign_key "incidents", "monitors"
  add_foreign_key "monitors", "projects"
  add_foreign_key "projects", "users"
end
