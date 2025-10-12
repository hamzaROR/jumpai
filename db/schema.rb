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

ActiveRecord::Schema[8.0].define(version: 2025_10_12_114406) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "conversations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_conversations_on_user_id"
  end

  create_table "documents", force: :cascade do |t|
    t.string "title"
    t.text "content"
    t.string "source"
    t.vector "embedding", limit: 1024
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["embedding"], name: "index_documents_on_embedding", using: :ivfflat
  end

  create_table "gmail_emails", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "gmail_message_id"
    t.string "thread_id"
    t.string "sender"
    t.string "subject"
    t.text "snippet"
    t.text "body"
    t.datetime "received_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.vector "embedding", limit: 1024
    t.index ["embedding"], name: "index_gmail_emails_on_embedding", using: :ivfflat
    t.index ["user_id"], name: "index_gmail_emails_on_user_id"
  end

  create_table "google_calendar_events", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "google_event_id"
    t.string "title"
    t.text "description"
    t.datetime "start_time"
    t.datetime "end_time"
    t.text "attendees"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.vector "embedding", limit: 1024
    t.index ["embedding"], name: "index_google_calendar_events_on_embedding", using: :ivfflat
    t.index ["user_id"], name: "index_google_calendar_events_on_user_id"
  end

  create_table "hubspot_accounts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "portal_id"
    t.text "access_token"
    t.text "refresh_token"
    t.datetime "expires_at"
    t.string "scope"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_hubspot_accounts_on_user_id"
  end

  create_table "hubspot_contacts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "hubspot_id"
    t.string "email"
    t.string "first_name"
    t.string "last_name"
    t.jsonb "properties"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.vector "embedding", limit: 1024
    t.index ["embedding"], name: "index_hubspot_contacts_on_embedding", using: :ivfflat
    t.index ["user_id"], name: "index_hubspot_contacts_on_user_id"
  end

  create_table "instructions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.text "instruction_text"
    t.boolean "active"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_instructions_on_user_id"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "conversation_id", null: false
    t.string "role"
    t.text "content"
    t.jsonb "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["conversation_id"], name: "index_messages_on_conversation_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "task_type"
    t.string "state"
    t.jsonb "payload"
    t.datetime "next_run_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_tasks_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "provider"
    t.string "uid"
    t.text "access_token"
    t.text "refresh_token"
    t.datetime "token_expires_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "conversations", "users"
  add_foreign_key "gmail_emails", "users"
  add_foreign_key "google_calendar_events", "users"
  add_foreign_key "hubspot_accounts", "users"
  add_foreign_key "hubspot_contacts", "users"
  add_foreign_key "instructions", "users"
  add_foreign_key "messages", "conversations"
  add_foreign_key "tasks", "users"
end
