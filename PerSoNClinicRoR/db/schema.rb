# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# Note that this schema.rb definition is the authoritative source for your
# database schema. If you need to create the application database on another
# system, you should be using db:schema:load, not running all the migrations
# from scratch. The latter is a flawed and unsustainable approach (the more migrations
# you'll amass, the slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2021_11_02_070625) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "pgcrypto"
  enable_extension "plpgsql"

  create_table "abuses", force: :cascade do |t|
    t.integer "wall_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["user_id"], name: "index_abuses_on_user_id"
    t.index ["wall_id"], name: "index_abuses_on_wall_id"
  end

  create_table "account_statuses", force: :cascade do |t|
    t.string "name"
  end

  create_table "activities", force: :cascade do |t|
    t.integer "wall_id", null: false
    t.integer "activity_type_id", null: false
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "activity_details", force: :cascade do |t|
    t.integer "user_id"
    t.integer "user_activity_id"
    t.string "activity_module_name"
    t.string "activity_type"
    t.integer "activity_attribute_id"
    t.datetime "start_time"
    t.datetime "end_time"
    t.datetime "view_start_time"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "view_end_time"
  end

  create_table "activity_types", force: :cascade do |t|
    t.string "activity_type"
  end

  create_table "answer_choices", force: :cascade do |t|
    t.integer "journal_question_id"
    t.string "choice_text"
  end

  create_table "answer_types", force: :cascade do |t|
    t.string "name"
  end

  create_table "audits", force: :cascade do |t|
    t.integer "user_id"
    t.string "module_name"
    t.datetime "start_time"
    t.datetime "end_time"
    t.string "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "parent_start_time"
    t.integer "healthcoach_user_id", default: 1, null: false
    t.integer "spent_minutes", default: 0, null: false
    t.string "actions", default: "monitor", null: false
  end

  create_table "circles", force: :cascade do |t|
    t.integer "owner_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "counsellor_types", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "coupons", force: :cascade do |t|
    t.bigint "enterprise_subscription_id"
    t.bigint "subscription_id"
    t.datetime "usage_date"
    t.string "coupon", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["enterprise_subscription_id"], name: "index_coupons_on_enterprise_subscription_id"
    t.index ["subscription_id"], name: "index_coupons_on_subscription_id"
  end

  create_table "creditcard_types", force: :cascade do |t|
    t.string "card_name"
  end

  create_table "delayed_jobs", force: :cascade do |t|
    t.integer "priority", default: 0, null: false
    t.integer "attempts", default: 0, null: false
    t.text "handler", null: false
    t.text "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string "locked_by"
    t.string "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["priority", "run_at"], name: "delayed_jobs_priority"
  end

  create_table "depression_answer_types", force: :cascade do |t|
    t.string "answer_id"
    t.string "answer_text"
  end

  create_table "depression_answers", force: :cascade do |t|
    t.string "diagnostic_test_type"
    t.integer "user_id"
    t.integer "result_id"
    t.date "depression_date"
    t.string "depression_time"
    t.string "question_id"
    t.string "questions"
    t.string "answer"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "healthcoach_indicator", default: 0
    t.integer "healthcoach_user_id", default: 0
    t.string "results_score"
    t.string "results_severity"
  end

  create_table "depression_questions", force: :cascade do |t|
    t.string "questions", null: false
    t.string "diagnostic_type", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "depression_results", force: :cascade do |t|
    t.string "diagnostic_test_type"
    t.integer "user_id"
    t.date "depression_date"
    t.string "depression_time"
    t.string "location_key"
    t.string "location_city"
    t.string "weather_name"
    t.text "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "healthcoach_indicator", default: 0
    t.integer "healthcoach_user_id", default: 0
    t.integer "score", default: 0
    t.string "severity"
    t.string "max_temperature"
    t.string "min_temperature"
    t.string "lat_long"
    t.string "pressure_metric"
    t.string "pressure_imperial"
    t.string "humidity"
    t.index ["healthcoach_indicator"], name: "index_depression_results_on_healthcoah_id"
    t.index ["healthcoach_user_id"], name: "index_depression_results_on_healthcoah_userid"
    t.index ["user_id"], name: "index_depression_results_on_user_id"
  end

  create_table "depression_widgets", force: :cascade do |t|
    t.integer "depression_level", default: 0
    t.date "depression_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "user_id", null: false
    t.string "depression_time"
    t.string "location_key"
    t.string "weather_name"
    t.string "location_city"
    t.text "description"
    t.integer "healthcoach_indicator", default: 0
    t.integer "healthcoach_user_id", default: 0
    t.integer "widget_entry", default: 0
    t.string "status"
    t.string "max_temperature"
    t.string "min_temperature"
    t.string "lat_long"
    t.string "pressure_metric"
    t.string "pressure_imperial"
    t.string "humidity"
    t.index ["depression_level"], name: "index_depression_widgets_on_depression_level"
    t.index ["healthcoach_indicator"], name: "index_depression_widgets_on_healthcoah_id"
    t.index ["healthcoach_user_id"], name: "index_depression_widgets_on_healthcoah_userid"
    t.index ["user_id"], name: "index_depression_widgets_on_user_id"
  end

  create_table "drug_types", force: :cascade do |t|
    t.string "name"
    t.string "unit_of_measurement"
  end

  create_table "edit_entries", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "goal_setting_id"
    t.string "activity"
    t.date "event_date"
    t.integer "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "location"
    t.integer "consumption_count"
    t.index ["circle_id"], name: "index_edit_entries_on_circle_id"
    t.index ["goal_setting_id"], name: "index_edit_entries_on_goal_setting_id"
    t.index ["user_id"], name: "index_edit_entries_on_user_id"
  end

  create_table "enterprise_subscriptions", force: :cascade do |t|
    t.string "name", null: false
    t.float "percentage_off"
    t.float "amount_off"
    t.integer "number_of_subscriptions", null: false
    t.datetime "end_of_subscription"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "forum_abuses", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["forum_id", "id"], name: "forum_pk_abuses", unique: true
  end

  create_table "forum_activities", force: :cascade do |t|
    t.integer "forum_id", null: false
    t.integer "activity_type_id", null: false
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_comment_abuses", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["forum_id", "id"], name: "forum_pk_comment_abuses", unique: true
  end

  create_table "forum_comment_dislikes", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_comment_likes", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_dislikes", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_high_fives", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_likes", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_media_views", force: :cascade do |t|
    t.integer "user_id"
    t.integer "forum_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forumattachments", force: :cascade do |t|
    t.integer "forum_id"
    t.string "forums_file_name"
    t.string "forums_content_type"
    t.integer "forums_file_size"
    t.datetime "forums_updated_at"
    t.text "forums_url_original"
    t.text "sha_key"
  end

  create_table "forums", force: :cascade do |t|
    t.integer "parent_id"
    t.integer "from_user_id"
    t.integer "circle_id"
    t.text "content"
    t.string "location"
    t.string "shared_with"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "abuse_count", default: 0
    t.boolean "is_abuse_action_taken"
    t.integer "abuse_action_taken_by"
    t.string "abuse_action"
    t.datetime "abuse_action_taken_at"
    t.integer "threat_level_id"
    t.integer "high_five_count"
    t.integer "healthcoach_indicator", default: 0
    t.integer "healthcoach_user_id", default: 0
    t.string "topic"
    t.integer "like_count", default: 0, null: false
    t.integer "dislike_count", default: 0, null: false
    t.integer "comment_count", default: 0, null: false
    t.index ["circle_id"], name: "index_forums_on_circle_id"
    t.index ["from_user_id"], name: "index_forums_on_from_user_id"
    t.index ["parent_id"], name: "index_forums_on_parent_id"
  end

  create_table "goal_methods", force: :cascade do |t|
    t.string "name"
  end

  create_table "goal_setting_quit_reasons", force: :cascade do |t|
    t.integer "goal_setting_id"
    t.integer "quit_reason_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["goal_setting_id"], name: "index_goal_setting_quit_reasons_on_goal_setting_id"
  end

  create_table "goal_settings", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "current_consumption"
    t.integer "target_rate"
    t.integer "goal_method_id"
    t.date "goal_start_date"
    t.date "goal_end_date"
    t.string "image_file_name"
    t.string "image_content_type"
    t.integer "image_file_size"
    t.datetime "image_updated_at"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "location"
    t.index ["circle_id"], name: "index_goal_settings_on_circle_id"
    t.index ["user_id"], name: "index_goal_settings_on_user_id"
  end

  create_table "high_fives", force: :cascade do |t|
    t.integer "wall_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["wall_id"], name: "index_high_fives_on_wall_id"
  end

  create_table "journal_answers", force: :cascade do |t|
    t.integer "journal_id"
    t.integer "journal_question_id"
    t.string "answer"
    t.index ["journal_id"], name: "index_journal_answers_on_journal_id"
    t.index ["journal_question_id"], name: "index_journal_answers_on_journal_question_id"
  end

  create_table "journal_questions", force: :cascade do |t|
    t.text "question_text"
    t.integer "answer_type_id"
  end

  create_table "journal_reports", force: :cascade do |t|
    t.integer "user_activity_id"
    t.integer "user_id"
    t.string "write_attribute_ids"
    t.string "read_attribute_ids"
    t.integer "read_attribute_count"
    t.string "location"
    t.datetime "start_time"
    t.datetime "end_time"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "journals", force: :cascade do |t|
    t.integer "user_id"
    t.string "title"
    t.text "content"
    t.string "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "healthcoach_user_id"
    t.integer "healthcoach_indicator"
    t.index ["user_id"], name: "index_journals_on_user_id"
  end

  create_table "libraries", force: :cascade do |t|
    t.string "title"
    t.string "author"
    t.text "description"
    t.string "cover_file_name"
    t.string "cover_content_type"
    t.integer "cover_file_size"
    t.datetime "cover_updated_at"
    t.string "item_file_name"
    t.string "item_content_type"
    t.integer "item_file_size"
    t.datetime "item_updated_at"
    t.string "link_url"
    t.integer "uploaded_by"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "library_reports", force: :cascade do |t|
    t.text "name"
    t.integer "library_id"
    t.integer "user_id"
    t.datetime "enter_library_time"
    t.string "library_link"
    t.datetime "library_link_click_time"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "time_nextclick"
  end

  create_table "media_views", force: :cascade do |t|
    t.integer "user_id"
    t.integer "wall_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["user_id"], name: "index_media_views_on_user_id"
    t.index ["wall_id"], name: "index_media_views_on_wall_id"
  end

  create_table "meeting_attendees", force: :cascade do |t|
    t.bigint "meeting_id"
    t.bigint "user_id"
    t.json "attendee_details"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "confirmed_at"
    t.string "confirmation_token"
    t.index ["meeting_id"], name: "index_meeting_attendees_on_meeting_id"
    t.index ["user_id"], name: "index_meeting_attendees_on_user_id"
  end

  create_table "meetings", force: :cascade do |t|
    t.datetime "start_time"
    t.datetime "end_time"
    t.bigint "scheduler_id"
    t.json "meeting_details"
    t.datetime "meeting_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "scheduler_details"
    t.string "change_reason"
    t.text "meeting_note"
    t.string "duration"
    t.datetime "actual_start_time"
    t.datetime "actual_end_time"
    t.index ["scheduler_id"], name: "index_meetings_on_scheduler_id"
  end

  create_table "membership_histories", force: :cascade do |t|
    t.bigint "user_id"
    t.bigint "user_healthcoach_id"
    t.datetime "start_date"
    t.datetime "end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.float "amount"
    t.index ["user_healthcoach_id"], name: "index_membership_histories_on_user_healthcoach_id"
    t.index ["user_id"], name: "index_membership_histories_on_user_id"
  end

  create_table "messagelogs", force: :cascade do |t|
    t.string "messagesid"
    t.string "phonenumber"
    t.string "direction"
    t.datetime "eventdate"
    t.string "message"
    t.string "status"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "activity_id"
    t.integer "user_id", null: false
    t.boolean "read"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "oauth_access_grants", force: :cascade do |t|
    t.integer "resource_owner_id", null: false
    t.integer "application_id", null: false
    t.string "token", null: false
    t.integer "expires_in", null: false
    t.text "redirect_uri", null: false
    t.datetime "created_at", null: false
    t.datetime "revoked_at"
    t.string "scopes"
    t.index ["token"], name: "index_oauth_access_grants_on_token", unique: true
  end

  create_table "oauth_access_tokens", force: :cascade do |t|
    t.integer "resource_owner_id"
    t.integer "application_id"
    t.string "token", null: false
    t.string "refresh_token"
    t.integer "expires_in"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.string "scopes"
    t.index ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true
    t.index ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id"
    t.index ["token"], name: "index_oauth_access_tokens_on_token", unique: true
  end

  create_table "oauth_applications", force: :cascade do |t|
    t.string "name", null: false
    t.string "uid", null: false
    t.string "secret", null: false
    t.text "redirect_uri", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["uid"], name: "index_oauth_applications_on_uid", unique: true
  end

  create_table "pain_locations", force: :cascade do |t|
    t.string "location", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "pain_names", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "pain_symptoms", force: :cascade do |t|
    t.string "Symptoms_name", limit: 1000000, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "Symptoms_type", null: false
  end

  create_table "pain_types", id: false, force: :cascade do |t|
    t.integer "id", default: 0, null: false
    t.string "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "pain_type"
    t.string "pain_type_es"
  end

  create_table "pain_types_OLD", force: :cascade do |t|
    t.string "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "pain_type"
  end

  create_table "pains", force: :cascade do |t|
    t.string "name", null: false
    t.string "location", null: false
    t.string "other_type"
    t.string "pain_symptoms"
    t.string "other_symptoms"
    t.integer "pain_level"
    t.text "description"
    t.date "scheduling_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "user_id", null: false
    t.string "city"
    t.string "zip_code"
    t.string "climate_name"
    t.string "status", null: false
    t.integer "healthcoach_indicator", default: 0, null: false
    t.string "pain_type"
    t.string "scheduling_time", limit: 50
    t.string "location_key"
    t.integer "healthcoach_user_id", default: 0
    t.string "max_temperature"
    t.string "min_temperature"
    t.string "lat_long"
    t.string "pressure_metric"
    t.string "pressure_imperial"
    t.string "humidity"
    t.index ["healthcoach_indicator"], name: "index_pains_on_healthcoach_ind"
    t.index ["healthcoach_user_id"], name: "index_pains_on_healthcoach_user_id"
    t.index ["user_id"], name: "index_pains_on_user_id"
  end

  create_table "pains_symptoms", force: :cascade do |t|
    t.string "symptoms", limit: 1000000, null: false
    t.string "symptoms_type", null: false
    t.integer "parent_id", default: 0
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "attributes", limit: 1000000, default: "0"
    t.string "symptoms_es", limit: 100000
  end

  create_table "pains_symptoms_old", force: :cascade do |t|
    t.string "symptoms", limit: 1000000, null: false
    t.string "symptoms_type", null: false
    t.integer "parent_id", default: 0
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "painsymptom_answers", force: :cascade do |t|
    t.integer "pains_id"
    t.integer "painsymptom_question_id"
    t.string "answer"
    t.string "attribute_type"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "painsymptom_id"
    t.string "status"
    t.string "other_symptoms"
  end

  create_table "painsymptom_questions", force: :cascade do |t|
    t.string "question", limit: 999, null: false
    t.integer "question_type", null: false
    t.string "symptom_term", limit: 999, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "question_es", limit: 999
  end

  create_table "quit_reasons", force: :cascade do |t|
    t.string "name"
  end

  create_table "rails_push_notifications_apns_apps", force: :cascade do |t|
    t.text "apns_dev_cert"
    t.text "apns_prod_cert"
    t.boolean "sandbox_mode"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "rails_push_notifications_gcm_apps", force: :cascade do |t|
    t.string "gcm_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "rails_push_notifications_mpns_apps", force: :cascade do |t|
    t.text "cert"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "rails_push_notifications_notifications", force: :cascade do |t|
    t.text "destinations"
    t.integer "app_id"
    t.string "app_type"
    t.text "data"
    t.text "results"
    t.integer "success"
    t.integer "failed"
    t.boolean "sent", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["app_id", "app_type", "sent"], name: "app_and_sent_index_on_rails_push_notifications"
  end

  create_table "relationship_types", force: :cascade do |t|
    t.string "name"
  end

  create_table "responsetexts", force: :cascade do |t|
    t.string "keyword"
    t.string "response"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
  end

  create_table "sms_entries", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "goal_setting_id"
    t.string "activity"
    t.date "event_date"
    t.integer "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "consumption_count"
    t.index ["circle_id"], name: "index_sms_entries_on_circle_id"
    t.index ["goal_setting_id"], name: "index_sms_entries_on_goal_setting_id"
    t.index ["user_id"], name: "index_sms_entries_on_user_id"
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "user_id"
    t.string "stripe_subscription_id"
    t.float "amount"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "creator_id"
    t.string "coupon_duration"
    t.string "promotion_code_id"
    t.bigint "enterprise_subscription_id"
    t.string "status"
    t.integer "duration"
    t.index ["enterprise_subscription_id"], name: "index_subscriptions_on_enterprise_subscription_id"
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "textmessages", force: :cascade do |t|
    t.string "text"
    t.string "type"
  end

  create_table "therapists", force: :cascade do |t|
    t.integer "parent_id"
    t.integer "user_id"
    t.text "content"
    t.string "location"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "threat_levels", force: :cascade do |t|
    t.string "description"
    t.integer "threat_value"
  end

  create_table "user_activities", force: :cascade do |t|
    t.integer "user_id"
    t.string "module_name"
    t.datetime "start_time"
    t.datetime "end_time"
    t.string "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "parent_start_time"
  end

  create_table "user_circle_roles", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "role_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "relationship_type_id"
    t.index ["circle_id"], name: "index_user_circle_roles_on_circle_id"
    t.index ["role_id"], name: "index_user_circle_roles_on_role_id"
    t.index ["user_id"], name: "index_user_circle_roles_on_user_id"
  end

  create_table "user_device_data", force: :cascade do |t|
    t.integer "user_id"
    t.text "registration_id"
    t.string "device_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_drug_costs", force: :cascade do |t|
    t.integer "user_id"
    t.integer "drug_type_id"
    t.integer "goal_setting_id"
    t.float "cost_per_unit"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["drug_type_id"], name: "index_user_drug_costs_on_drug_type_id"
    t.index ["goal_setting_id"], name: "index_user_drug_costs_on_goal_setting_id"
    t.index ["user_id"], name: "index_user_drug_costs_on_user_id"
  end

  create_table "user_drug_data", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "goal_setting_id"
    t.date "event_date"
    t.integer "target_count"
    t.integer "consumption_count"
    t.integer "restricted_count"
    t.string "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["circle_id"], name: "index_user_drug_data_on_circle_id"
    t.index ["goal_setting_id"], name: "index_user_drug_data_on_goal_setting_id"
    t.index ["user_id"], name: "index_user_drug_data_on_user_id"
  end

  create_table "user_drug_packs", force: :cascade do |t|
    t.integer "goal_setting_id"
    t.integer "user_id"
    t.string "pack_name"
    t.float "pack_cost"
    t.integer "quantity_per_pack"
    t.float "cost_per_unit"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "drug_type_id", default: 1
    t.index ["goal_setting_id"], name: "index_user_drug_packs_on_goal_setting_id"
    t.index ["user_id"], name: "index_user_drug_packs_on_user_id"
  end

  create_table "user_forums", force: :cascade do |t|
    t.integer "forum_id"
    t.integer "circle_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["circle_id"], name: "index_user_forums_on_circle_id"
    t.index ["forum_id"], name: "index_user_forums_on_forum_id"
    t.index ["user_id"], name: "index_user_forums_on_user_id"
  end

  create_table "user_healthcoaches", force: :cascade do |t|
    t.integer "user_id"
    t.string "healthcoach_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_payments", force: :cascade do |t|
    t.integer "user_id"
    t.date "registered_date"
    t.date "subs_start_date"
    t.date "subs_end_date"
    t.string "total_month"
    t.float "discount"
    t.float "total_amount"
    t.string "credit_card_name"
    t.string "credit_card_type"
    t.string "credit_card_number"
    t.string "exp_month"
    t.string "exp_year"
    t.string "cvv"
    t.string "time_zone", default: "America/New_York"
    t.integer "created_by"
    t.integer "updated_by"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "doctor_id"
  end

  create_table "user_verifications", force: :cascade do |t|
    t.string "email"
    t.string "verification_code"
    t.boolean "is_verified", default: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_walls", force: :cascade do |t|
    t.integer "wall_id"
    t.integer "circle_id"
    t.integer "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.index ["circle_id"], name: "index_user_walls_on_circle_id"
    t.index ["user_id"], name: "index_user_walls_on_user_id"
    t.index ["wall_id"], name: "index_user_walls_on_wall_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet "current_sign_in_ip"
    t.inet "last_sign_in_ip"
    t.string "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer "invitation_limit"
    t.integer "invited_by_id"
    t.string "invited_by_type"
    t.string "screen_name"
    t.string "age_group"
    t.string "first_name"
    t.string "last_name"
    t.string "gender"
    t.string "city"
    t.string "state"
    t.integer "account_status_id"
    t.boolean "is_admin", default: false
    t.string "profile_picture"
    t.integer "created_by"
    t.integer "updated_by"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "location"
    t.string "phone"
    t.string "preferred"
    t.string "avatar_file_name"
    t.string "avatar_content_type"
    t.integer "avatar_file_size"
    t.datetime "avatar_updated_at"
    t.string "background_image_file_name"
    t.string "background_image_content_type"
    t.integer "background_image_file_size"
    t.datetime "background_image_updated_at"
    t.string "phone_status"
    t.string "activation_code"
    t.string "old_screen_name"
    t.string "time_zone", default: "America/New_York"
    t.boolean "sms_subscription", default: false, null: false
    t.string "subscription_date", limit: 50
    t.integer "healthcoach_indicator", default: 0, null: false
    t.integer "pain_module", default: 0, null: false
    t.integer "smoking_module", default: 0, null: false
    t.integer "depression_module", default: 0, null: false
    t.integer "healthcoach_user_id", default: 0
    t.integer "health_coach_invited", default: 0
    t.integer "forum_count", default: 0
    t.boolean "is_superadmin", default: false, null: false
    t.string "description"
    t.string "healthcoach_invited_date_time", limit: 30
    t.string "app_language", limit: 100
    t.string "notification_token", default: -> { "gen_random_uuid()" }
    t.string "stripe_customer_id"
    t.boolean "is_marketing"
    t.bigint "counsellor_type_id"
    t.text "focus"
    t.text "licenses_and_certifications"
    t.text "clinical_approaches"
    t.integer "years_of_experience", default: 0, null: false
    t.index ["counsellor_type_id"], name: "index_users_on_counsellor_type_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["first_name"], name: "index_users_on_first_name"
    t.index ["last_name"], name: "index_users_on_last_name"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "wallattachments", force: :cascade do |t|
    t.integer "wall_id"
    t.string "wallupload_file_name"
    t.string "wallupload_content_type"
    t.integer "wallupload_file_size"
    t.datetime "wallupload_updated_at"
    t.text "wallupload_url_original"
    t.text "sha_key"
  end

  create_table "walls", force: :cascade do |t|
    t.integer "parent_id"
    t.integer "from_user_id"
    t.integer "circle_id"
    t.text "content"
    t.string "location"
    t.string "shared_with"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer "abuse_count", default: 0
    t.boolean "is_abuse_action_taken", default: false
    t.integer "abuse_action_taken_by"
    t.string "abuse_action"
    t.datetime "abuse_action_taken_at"
    t.integer "threat_level_id"
    t.integer "high_five_count", default: 0
    t.integer "healthcoach_indicator", default: 0, null: false
    t.integer "healthcoach_user_id"
    t.index ["circle_id"], name: "index_walls_on_circle_id"
    t.index ["parent_id"], name: "index_walls_on_parent_id"
  end

  create_table "weathers", force: :cascade do |t|
    t.string "location_key"
    t.string "city"
    t.string "zipcode"
    t.string "weather_category"
    t.string "max_temperature"
    t.string "min_temperature"
    t.string "indices"
    t.string "pain_name"
    t.string "pain_value"
    t.string "pain_ascending"
    t.string "pain_category"
    t.date "forecast_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "pressure_metric"
    t.string "pressure_imperial"
    t.string "humidity"
  end

  create_table "weight_logs", force: :cascade do |t|
    t.float "weight"
    t.date "weight_entered_date"
    t.string "weight_entered_time"
    t.string "weight_measurement"
    t.integer "user_id", null: false
    t.integer "healthcoach_user_id", default: 0
    t.string "status", null: false
    t.integer "healthcoach_indicator", default: 0, null: false
    t.string "location_key"
    t.string "max_temperature"
    t.string "min_temperature"
    t.string "lat_long"
    t.string "pressure_metric"
    t.string "pressure_imperial"
    t.string "humidity"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "location_city"
    t.string "weather_name"
  end

  create_table "widget_entries", force: :cascade do |t|
    t.integer "user_id"
    t.integer "circle_id"
    t.integer "goal_setting_id"
    t.string "activity"
    t.date "event_date"
    t.integer "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string "location"
    t.integer "consumption_count"
    t.index ["circle_id"], name: "index_widget_entries_on_circle_id"
    t.index ["goal_setting_id"], name: "index_widget_entries_on_goal_setting_id"
    t.index ["user_id"], name: "index_widget_entries_on_user_id"
  end

  add_foreign_key "coupons", "enterprise_subscriptions"
  add_foreign_key "coupons", "subscriptions"
  add_foreign_key "meetings", "users", column: "scheduler_id"
  add_foreign_key "membership_histories", "users"
  add_foreign_key "membership_histories", "users", column: "user_healthcoach_id"
  add_foreign_key "subscriptions", "users"
end
