# encoding: UTF-8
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

ActiveRecord::Schema.define(version: 20200528171838) do

  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "abuses", force: true do |t|
    t.integer  "wall_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "abuses", ["user_id"], name: "index_abuses_on_user_id", using: :btree
  add_index "abuses", ["wall_id"], name: "index_abuses_on_wall_id", using: :btree

  create_table "account_statuses", force: true do |t|
    t.string "name"
  end

  create_table "activities", force: true do |t|
    t.integer  "wall_id",          null: false
    t.integer  "activity_type_id", null: false
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "activity_details", force: true do |t|
    t.integer  "user_id"
    t.integer  "user_activity_id"
    t.string   "activity_module_name"
    t.string   "activity_type"
    t.integer  "activity_attribute_id"
    t.datetime "start_time"
    t.datetime "end_time"
    t.datetime "view_start_time"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "view_end_time"
  end

  create_table "activity_types", force: true do |t|
    t.string "activity_type"
  end

  create_table "answer_choices", force: true do |t|
    t.integer "journal_question_id"
    t.string  "choice_text"
  end

  create_table "answer_types", force: true do |t|
    t.string "name"
  end

  create_table "audits", force: true do |t|
    t.integer  "user_id"
    t.string   "module_name"
    t.datetime "start_time"
    t.datetime "end_time"
    t.string   "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "parent_start_time"
    t.integer  "healthcoach_user_id", default: 1,         null: false
    t.integer  "spent_minutes",       default: 0,         null: false
    t.string   "actions",             default: "monitor", null: false
  end

  create_table "circles", force: true do |t|
    t.integer  "owner_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "creditcard_types", force: true do |t|
    t.string "card_name", limit: nil
  end

  create_table "delayed_jobs", force: true do |t|
    t.integer  "priority",   default: 0, null: false
    t.integer  "attempts",   default: 0, null: false
    t.text     "handler",                null: false
    t.text     "last_error"
    t.datetime "run_at"
    t.datetime "locked_at"
    t.datetime "failed_at"
    t.string   "locked_by"
    t.string   "queue"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "delayed_jobs", ["priority", "run_at"], name: "delayed_jobs_priority", using: :btree

  create_table "depression_answer_types", force: true do |t|
    t.string "answer_id",   limit: nil
    t.string "answer_text", limit: nil
  end

  create_table "depression_answers", force: true do |t|
    t.string   "diagnostic_test_type"
    t.integer  "user_id"
    t.integer  "result_id"
    t.date     "depression_date"
    t.string   "depression_time"
    t.string   "question_id",           limit: nil
    t.string   "questions",             limit: nil
    t.string   "answer",                limit: nil
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "healthcoach_indicator",             default: 0
    t.integer  "healthcoach_user_id",               default: 0
    t.string   "results_score",         limit: nil
    t.string   "results_severity",      limit: nil
  end

  create_table "depression_questions", force: true do |t|
    t.string   "questions",       null: false
    t.string   "diagnostic_type", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "depression_results", force: true do |t|
    t.string   "diagnostic_test_type"
    t.integer  "user_id"
    t.date     "depression_date"
    t.string   "depression_time"
    t.string   "location_key"
    t.string   "location_city"
    t.string   "weather_name"
    t.text     "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "healthcoach_indicator",             default: 0
    t.integer  "healthcoach_user_id",               default: 0
    t.integer  "score",                             default: 0
    t.string   "severity",              limit: nil
    t.string   "max_temperature",       limit: nil
    t.string   "min_temperature",       limit: nil
    t.string   "lat_long",              limit: nil
    t.string   "pressure_metric"
    t.string   "pressure_imperial"
    t.string   "humidity"
  end

  add_index "depression_results", ["healthcoach_indicator"], name: "index_depression_results_on_healthcoah_id", using: :btree
  add_index "depression_results", ["healthcoach_user_id"], name: "index_depression_results_on_healthcoah_userid", using: :btree
  add_index "depression_results", ["user_id"], name: "index_depression_results_on_user_id", using: :btree

  create_table "depression_widgets", force: true do |t|
    t.integer  "depression_level",                  default: 0
    t.date     "depression_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "user_id",                                       null: false
    t.string   "depression_time",       limit: nil
    t.string   "location_key",          limit: nil
    t.string   "weather_name",          limit: nil
    t.string   "location_city",         limit: nil
    t.text     "description"
    t.integer  "healthcoach_indicator",             default: 0
    t.integer  "healthcoach_user_id",               default: 0
    t.integer  "widget_entry",                      default: 0
    t.string   "status",                limit: nil
    t.string   "max_temperature",       limit: nil
    t.string   "min_temperature",       limit: nil
    t.string   "lat_long",              limit: nil
    t.string   "pressure_metric"
    t.string   "pressure_imperial"
    t.string   "humidity"
  end

  add_index "depression_widgets", ["depression_level"], name: "index_depression_widgets_on_depression_level", using: :btree
  add_index "depression_widgets", ["healthcoach_indicator"], name: "index_depression_widgets_on_healthcoah_id", using: :btree
  add_index "depression_widgets", ["healthcoach_user_id"], name: "index_depression_widgets_on_healthcoah_userid", using: :btree
  add_index "depression_widgets", ["user_id"], name: "index_depression_widgets_on_user_id", using: :btree

  create_table "drug_types", force: true do |t|
    t.string "name"
    t.string "unit_of_measurement"
  end

  create_table "edit_entries", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "goal_setting_id"
    t.string   "activity"
    t.date     "event_date"
    t.integer  "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "location"
    t.integer  "consumption_count"
  end

  add_index "edit_entries", ["circle_id"], name: "index_edit_entries_on_circle_id", using: :btree
  add_index "edit_entries", ["goal_setting_id"], name: "index_edit_entries_on_goal_setting_id", using: :btree
  add_index "edit_entries", ["user_id"], name: "index_edit_entries_on_user_id", using: :btree

  create_table "forum_abuses", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "forum_abuses", ["forum_id", "id"], name: "forum_pk_abuses", unique: true, using: :btree

  create_table "forum_activities", force: true do |t|
    t.integer  "forum_id",         null: false
    t.integer  "activity_type_id", null: false
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_comment_abuses", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "forum_comment_abuses", ["forum_id", "id"], name: "forum_pk_comment_abuses", unique: true, using: :btree

  create_table "forum_comment_dislikes", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_comment_likes", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_dislikes", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_high_fives", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_likes", force: true do |t|
    t.integer  "forum_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forum_media_views", force: true do |t|
    t.integer  "user_id"
    t.integer  "forum_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "forumattachments", force: true do |t|
    t.integer  "forum_id"
    t.string   "forums_file_name"
    t.string   "forums_content_type"
    t.integer  "forums_file_size"
    t.datetime "forums_updated_at"
    t.text     "forums_url_original"
    t.text     "sha_key"
  end

  create_table "forums", force: true do |t|
    t.integer  "parent_id"
    t.integer  "from_user_id"
    t.integer  "circle_id"
    t.text     "content"
    t.string   "location"
    t.string   "shared_with"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "abuse_count",                       default: 0
    t.boolean  "is_abuse_action_taken"
    t.integer  "abuse_action_taken_by"
    t.string   "abuse_action"
    t.datetime "abuse_action_taken_at"
    t.integer  "threat_level_id"
    t.integer  "high_five_count"
    t.integer  "healthcoach_indicator",             default: 0
    t.integer  "healthcoach_user_id",               default: 0
    t.string   "topic",                 limit: nil
    t.integer  "like_count",                        default: 0, null: false
    t.integer  "dislike_count",                     default: 0, null: false
    t.integer  "comment_count",                     default: 0, null: false
  end

  add_index "forums", ["circle_id"], name: "index_forums_on_circle_id", using: :btree
  add_index "forums", ["from_user_id"], name: "index_forums_on_from_user_id", using: :btree
  add_index "forums", ["parent_id"], name: "index_forums_on_parent_id", using: :btree

  create_table "goal_methods", force: true do |t|
    t.string "name"
  end

  create_table "goal_setting_quit_reasons", force: true do |t|
    t.integer  "goal_setting_id"
    t.integer  "quit_reason_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "goal_setting_quit_reasons", ["goal_setting_id"], name: "index_goal_setting_quit_reasons_on_goal_setting_id", using: :btree

  create_table "goal_settings", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "current_consumption"
    t.integer  "target_rate"
    t.integer  "goal_method_id"
    t.date     "goal_start_date"
    t.date     "goal_end_date"
    t.string   "image_file_name"
    t.string   "image_content_type"
    t.integer  "image_file_size"
    t.datetime "image_updated_at"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "location"
  end

  add_index "goal_settings", ["circle_id"], name: "index_goal_settings_on_circle_id", using: :btree
  add_index "goal_settings", ["user_id"], name: "index_goal_settings_on_user_id", using: :btree

  create_table "high_fives", force: true do |t|
    t.integer  "wall_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "high_fives", ["wall_id"], name: "index_high_fives_on_wall_id", using: :btree

  create_table "journal_answers", force: true do |t|
    t.integer "journal_id"
    t.integer "journal_question_id"
    t.string  "answer"
  end

  add_index "journal_answers", ["journal_id"], name: "index_journal_answers_on_journal_id", using: :btree
  add_index "journal_answers", ["journal_question_id"], name: "index_journal_answers_on_journal_question_id", using: :btree

  create_table "journal_questions", force: true do |t|
    t.text    "question_text"
    t.integer "answer_type_id"
  end

  create_table "journal_reports", force: true do |t|
    t.integer  "user_activity_id"
    t.integer  "user_id"
    t.string   "write_attribute_ids"
    t.string   "read_attribute_ids"
    t.integer  "read_attribute_count"
    t.string   "location"
    t.datetime "start_time"
    t.datetime "end_time"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "journals", force: true do |t|
    t.integer  "user_id"
    t.string   "title"
    t.text     "content"
    t.string   "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "healthcoach_user_id"
    t.integer  "healthcoach_indicator"
  end

  add_index "journals", ["user_id"], name: "index_journals_on_user_id", using: :btree

  create_table "libraries", force: true do |t|
    t.string   "title"
    t.string   "author"
    t.text     "description"
    t.string   "cover_file_name"
    t.string   "cover_content_type"
    t.integer  "cover_file_size"
    t.datetime "cover_updated_at"
    t.string   "item_file_name"
    t.string   "item_content_type"
    t.integer  "item_file_size"
    t.datetime "item_updated_at"
    t.string   "link_url"
    t.integer  "uploaded_by"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "library_reports", force: true do |t|
    t.text     "name"
    t.integer  "library_id"
    t.integer  "user_id"
    t.datetime "enter_library_time"
    t.string   "library_link"
    t.datetime "library_link_click_time"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "time_nextclick"
  end

  create_table "media_views", force: true do |t|
    t.integer  "user_id"
    t.integer  "wall_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "media_views", ["user_id"], name: "index_media_views_on_user_id", using: :btree
  add_index "media_views", ["wall_id"], name: "index_media_views_on_wall_id", using: :btree

  create_table "messagelogs", force: true do |t|
    t.string   "messagesid"
    t.string   "phonenumber"
    t.string   "direction"
    t.datetime "eventdate"
    t.string   "message"
    t.string   "status"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "notifications", force: true do |t|
    t.integer  "activity_id"
    t.integer  "user_id",     null: false
    t.boolean  "read"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "oauth_access_grants", force: true do |t|
    t.integer  "resource_owner_id", null: false
    t.integer  "application_id",    null: false
    t.string   "token",             null: false
    t.integer  "expires_in",        null: false
    t.text     "redirect_uri",      null: false
    t.datetime "created_at",        null: false
    t.datetime "revoked_at"
    t.string   "scopes"
  end

  add_index "oauth_access_grants", ["token"], name: "index_oauth_access_grants_on_token", unique: true, using: :btree

  create_table "oauth_access_tokens", force: true do |t|
    t.integer  "resource_owner_id"
    t.integer  "application_id"
    t.string   "token",             null: false
    t.string   "refresh_token"
    t.integer  "expires_in"
    t.datetime "revoked_at"
    t.datetime "created_at",        null: false
    t.string   "scopes"
  end

  add_index "oauth_access_tokens", ["refresh_token"], name: "index_oauth_access_tokens_on_refresh_token", unique: true, using: :btree
  add_index "oauth_access_tokens", ["resource_owner_id"], name: "index_oauth_access_tokens_on_resource_owner_id", using: :btree
  add_index "oauth_access_tokens", ["token"], name: "index_oauth_access_tokens_on_token", unique: true, using: :btree

  create_table "oauth_applications", force: true do |t|
    t.string   "name",         null: false
    t.string   "uid",          null: false
    t.string   "secret",       null: false
    t.text     "redirect_uri", null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "oauth_applications", ["uid"], name: "index_oauth_applications_on_uid", unique: true, using: :btree

  create_table "pain_locations", force: true do |t|
    t.string   "location",   null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "pain_names", force: true do |t|
    t.string   "name",       null: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "pain_symptoms", force: true do |t|
    t.string   "Symptoms_name", limit: 1000000, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "Symptoms_type",                 null: false
  end

  create_table "pain_types", id: false, force: true do |t|
    t.integer  "id",           default: "nextval('pain_type_id_seq'::regclass)", null: false
    t.string   "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "pain_type"
    t.string   "pain_type_es"
  end

  create_table "pain_types_OLD", force: true do |t|
    t.string   "description"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "pain_type"
  end

  create_table "pains", force: true do |t|
    t.string   "name",                  limit: nil,             null: false
    t.string   "location",                                      null: false
    t.string   "other_type"
    t.string   "pain_symptoms",         limit: nil
    t.string   "other_symptoms",        limit: nil
    t.integer  "pain_level"
    t.text     "description"
    t.date     "scheduling_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "user_id",                                       null: false
    t.string   "city",                  limit: nil
    t.string   "zip_code",              limit: nil
    t.string   "climate_name",          limit: nil
    t.string   "status",                                        null: false
    t.integer  "healthcoach_indicator",             default: 0, null: false
    t.string   "pain_type",             limit: nil
    t.string   "scheduling_time",       limit: 50
    t.string   "location_key"
    t.integer  "healthcoach_user_id",               default: 0
    t.string   "max_temperature",       limit: nil
    t.string   "min_temperature",       limit: nil
    t.string   "lat_long",              limit: nil
    t.string   "pressure_metric"
    t.string   "pressure_imperial"
    t.string   "humidity"
  end

  add_index "pains", ["healthcoach_indicator"], name: "index_pains_on_healthcoach_ind", using: :btree
  add_index "pains", ["healthcoach_user_id"], name: "index_pains_on_healthcoach_user_id", using: :btree
  add_index "pains", ["user_id"], name: "index_pains_on_user_id", using: :btree

  create_table "pains_symptoms", force: true do |t|
    t.string   "symptoms",      limit: 1000000,               null: false
    t.string   "symptoms_type",                               null: false
    t.integer  "parent_id",                     default: 0
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "attributes",    limit: 1000000, default: "0"
    t.string   "symptoms_es",   limit: 100000
  end

  create_table "pains_symptoms_old", force: true do |t|
    t.string   "symptoms",      limit: 1000000,             null: false
    t.string   "symptoms_type",                             null: false
    t.integer  "parent_id",                     default: 0
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "painsymptom_answers", force: true do |t|
    t.integer  "pains_id"
    t.integer  "painsymptom_question_id"
    t.string   "answer",                  limit: nil
    t.string   "attribute_type",          limit: nil
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "painsymptom_id"
    t.string   "status"
    t.string   "other_symptoms",          limit: nil
  end

  create_table "painsymptom_questions", force: true do |t|
    t.string   "question",      limit: 999, null: false
    t.integer  "question_type",             null: false
    t.string   "symptom_term",  limit: 999, null: false
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "question_es",   limit: 999
  end

  create_table "quit_reasons", force: true do |t|
    t.string "name"
  end

  create_table "rails_push_notifications_apns_apps", force: true do |t|
    t.text     "apns_dev_cert"
    t.text     "apns_prod_cert"
    t.boolean  "sandbox_mode"
    t.datetime "created_at",     null: false
    t.datetime "updated_at",     null: false
  end

  create_table "rails_push_notifications_gcm_apps", force: true do |t|
    t.string   "gcm_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "rails_push_notifications_mpns_apps", force: true do |t|
    t.text     "cert"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "rails_push_notifications_notifications", force: true do |t|
    t.text     "destinations"
    t.integer  "app_id"
    t.string   "app_type"
    t.text     "data"
    t.text     "results"
    t.integer  "success"
    t.integer  "failed"
    t.boolean  "sent",         default: false
    t.datetime "created_at",                   null: false
    t.datetime "updated_at",                   null: false
  end

  add_index "rails_push_notifications_notifications", ["app_id", "app_type", "sent"], name: "app_and_sent_index_on_rails_push_notifications", using: :btree

  create_table "relationship_types", force: true do |t|
    t.string "name"
  end

  create_table "responsetexts", force: true do |t|
    t.string "keyword"
    t.string "response"
  end

  create_table "roles", force: true do |t|
    t.string "name"
  end

  create_table "sms_entries", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "goal_setting_id"
    t.string   "activity"
    t.date     "event_date"
    t.integer  "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "consumption_count"
  end

  add_index "sms_entries", ["circle_id"], name: "index_sms_entries_on_circle_id", using: :btree
  add_index "sms_entries", ["goal_setting_id"], name: "index_sms_entries_on_goal_setting_id", using: :btree
  add_index "sms_entries", ["user_id"], name: "index_sms_entries_on_user_id", using: :btree

  create_table "textmessages", force: true do |t|
    t.string "text"
    t.string "type"
  end

  create_table "therapists", force: true do |t|
    t.integer  "parent_id"
    t.integer  "user_id"
    t.text     "content"
    t.string   "location"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "threat_levels", force: true do |t|
    t.string  "description"
    t.integer "threat_value"
  end

  create_table "user_activities", force: true do |t|
    t.integer  "user_id"
    t.string   "module_name"
    t.datetime "start_time"
    t.datetime "end_time"
    t.string   "location"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.datetime "parent_start_time"
  end

  create_table "user_circle_roles", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "role_id"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "relationship_type_id"
  end

  add_index "user_circle_roles", ["circle_id"], name: "index_user_circle_roles_on_circle_id", using: :btree
  add_index "user_circle_roles", ["role_id"], name: "index_user_circle_roles_on_role_id", using: :btree
  add_index "user_circle_roles", ["user_id"], name: "index_user_circle_roles_on_user_id", using: :btree

  create_table "user_device_data", force: true do |t|
    t.integer  "user_id"
    t.text     "registration_id"
    t.string   "device_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_drug_costs", force: true do |t|
    t.integer  "user_id"
    t.integer  "drug_type_id"
    t.integer  "goal_setting_id"
    t.float    "cost_per_unit"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_drug_costs", ["drug_type_id"], name: "index_user_drug_costs_on_drug_type_id", using: :btree
  add_index "user_drug_costs", ["goal_setting_id"], name: "index_user_drug_costs_on_goal_setting_id", using: :btree
  add_index "user_drug_costs", ["user_id"], name: "index_user_drug_costs_on_user_id", using: :btree

  create_table "user_drug_data", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "goal_setting_id"
    t.date     "event_date"
    t.integer  "target_count"
    t.integer  "consumption_count"
    t.integer  "restricted_count"
    t.string   "location"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_drug_data", ["circle_id"], name: "index_user_drug_data_on_circle_id", using: :btree
  add_index "user_drug_data", ["goal_setting_id"], name: "index_user_drug_data_on_goal_setting_id", using: :btree
  add_index "user_drug_data", ["user_id"], name: "index_user_drug_data_on_user_id", using: :btree

  create_table "user_drug_packs", force: true do |t|
    t.integer  "goal_setting_id"
    t.integer  "user_id"
    t.string   "pack_name"
    t.float    "pack_cost"
    t.integer  "quantity_per_pack"
    t.float    "cost_per_unit"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "drug_type_id",      default: 1
  end

  add_index "user_drug_packs", ["goal_setting_id"], name: "index_user_drug_packs_on_goal_setting_id", using: :btree
  add_index "user_drug_packs", ["user_id"], name: "index_user_drug_packs_on_user_id", using: :btree

  create_table "user_forums", force: true do |t|
    t.integer  "forum_id"
    t.integer  "circle_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_forums", ["circle_id"], name: "index_user_forums_on_circle_id", using: :btree
  add_index "user_forums", ["forum_id"], name: "index_user_forums_on_forum_id", using: :btree
  add_index "user_forums", ["user_id"], name: "index_user_forums_on_user_id", using: :btree

  create_table "user_healthcoaches", force: true do |t|
    t.integer  "user_id"
    t.string   "healthcoach_type"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_payments", force: true do |t|
    t.integer  "user_id"
    t.date     "registered_date"
    t.date     "subs_start_date"
    t.date     "subs_end_date"
    t.string   "total_month"
    t.float    "discount"
    t.float    "total_amount"
    t.string   "credit_card_name",   limit: nil
    t.string   "credit_card_type"
    t.string   "credit_card_number"
    t.string   "exp_month"
    t.string   "exp_year"
    t.string   "cvv"
    t.string   "time_zone",                      default: "America/New_York"
    t.integer  "created_by"
    t.integer  "updated_by"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "doctor_id"
  end

  create_table "user_verifications", force: true do |t|
    t.string   "email"
    t.string   "verification_code"
    t.boolean  "is_verified",       default: false
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  create_table "user_walls", force: true do |t|
    t.integer  "wall_id"
    t.integer  "circle_id"
    t.integer  "user_id"
    t.datetime "created_at"
    t.datetime "updated_at"
  end

  add_index "user_walls", ["circle_id"], name: "index_user_walls_on_circle_id", using: :btree
  add_index "user_walls", ["user_id"], name: "index_user_walls_on_user_id", using: :btree
  add_index "user_walls", ["wall_id"], name: "index_user_walls_on_wall_id", using: :btree

  create_table "users", force: true do |t|
    t.string   "email",                                     default: "",                 null: false
    t.string   "encrypted_password",                        default: "",                 null: false
    t.string   "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer  "sign_in_count",                             default: 0,                  null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.inet     "current_sign_in_ip"
    t.inet     "last_sign_in_ip"
    t.string   "invitation_token"
    t.datetime "invitation_created_at"
    t.datetime "invitation_sent_at"
    t.datetime "invitation_accepted_at"
    t.integer  "invitation_limit"
    t.integer  "invited_by_id"
    t.string   "invited_by_type"
    t.string   "screen_name"
    t.string   "age_group"
    t.string   "first_name"
    t.string   "last_name"
    t.string   "gender"
    t.string   "city"
    t.string   "state"
    t.integer  "account_status_id"
    t.boolean  "is_admin",                                  default: false
    t.string   "profile_picture"
    t.integer  "created_by"
    t.integer  "updated_by"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "location"
    t.string   "phone"
    t.string   "preferred"
    t.string   "avatar_file_name"
    t.string   "avatar_content_type"
    t.integer  "avatar_file_size"
    t.datetime "avatar_updated_at"
    t.string   "background_image_file_name"
    t.string   "background_image_content_type"
    t.integer  "background_image_file_size"
    t.datetime "background_image_updated_at"
    t.string   "phone_status"
    t.string   "activation_code"
    t.string   "old_screen_name"
    t.string   "time_zone",                                 default: "America/New_York"
    t.boolean  "sms_subscription",                          default: false,              null: false
    t.string   "subscription_date",             limit: 50
    t.integer  "healthcoach_indicator",                     default: 0,                  null: false
    t.integer  "pain_module",                               default: 0,                  null: false
    t.integer  "smoking_module",                            default: 0,                  null: false
    t.integer  "depression_module",                         default: 0,                  null: false
    t.integer  "healthcoach_user_id",                       default: 0
    t.integer  "health_coach_invited",                      default: 0
    t.integer  "forum_count",                               default: 0
    t.boolean  "is_superadmin",                             default: false,              null: false
    t.string   "description",                   limit: nil
    t.string   "healthcoach_invited_date_time", limit: 30
    t.string   "app_language",                  limit: 100
  end

  add_index "users", ["email"], name: "index_users_on_email", unique: true, using: :btree
  add_index "users", ["first_name"], name: "index_users_on_first_name", using: :btree
  add_index "users", ["last_name"], name: "index_users_on_last_name", using: :btree
  add_index "users", ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true, using: :btree

  create_table "wallattachments", force: true do |t|
    t.integer  "wall_id"
    t.string   "wallupload_file_name"
    t.string   "wallupload_content_type"
    t.integer  "wallupload_file_size"
    t.datetime "wallupload_updated_at"
    t.text     "wallupload_url_original"
    t.text     "sha_key"
  end

  create_table "walls", force: true do |t|
    t.integer  "parent_id"
    t.integer  "from_user_id"
    t.integer  "circle_id"
    t.text     "content"
    t.string   "location"
    t.string   "shared_with"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.integer  "abuse_count",           default: 0
    t.boolean  "is_abuse_action_taken", default: false
    t.integer  "abuse_action_taken_by"
    t.string   "abuse_action"
    t.datetime "abuse_action_taken_at"
    t.integer  "threat_level_id"
    t.integer  "high_five_count",       default: 0
    t.integer  "healthcoach_indicator", default: 0,     null: false
    t.integer  "healthcoach_user_id"
  end

  add_index "walls", ["circle_id"], name: "index_walls_on_circle_id", using: :btree
  add_index "walls", ["parent_id"], name: "index_walls_on_parent_id", using: :btree

  create_table "weathers", force: true do |t|
    t.string   "location_key"
    t.string   "city"
    t.string   "zipcode"
    t.string   "weather_category"
    t.string   "max_temperature"
    t.string   "min_temperature"
    t.string   "indices"
    t.string   "pain_name"
    t.string   "pain_value"
    t.string   "pain_ascending"
    t.string   "pain_category"
    t.date     "forecast_date"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "pressure_metric"
    t.string   "pressure_imperial"
    t.string   "humidity"
  end

  create_table "weight_logs", force: true do |t|
    t.float    "weight"
    t.date     "weight_entered_date"
    t.string   "weight_entered_time",   limit: nil
    t.string   "weight_measurement",    limit: nil
    t.integer  "user_id",                                       null: false
    t.integer  "healthcoach_user_id",               default: 0
    t.string   "status",                                        null: false
    t.integer  "healthcoach_indicator",             default: 0, null: false
    t.string   "location_key"
    t.string   "max_temperature",       limit: nil
    t.string   "min_temperature",       limit: nil
    t.string   "lat_long",              limit: nil
    t.string   "pressure_metric"
    t.string   "pressure_imperial"
    t.string   "humidity"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "location_city",         limit: nil
    t.string   "weather_name",          limit: nil
  end

  create_table "widget_entries", force: true do |t|
    t.integer  "user_id"
    t.integer  "circle_id"
    t.integer  "goal_setting_id"
    t.string   "activity"
    t.date     "event_date"
    t.integer  "entry_count"
    t.datetime "created_at"
    t.datetime "updated_at"
    t.string   "location"
    t.integer  "consumption_count"
  end

  add_index "widget_entries", ["circle_id"], name: "index_widget_entries_on_circle_id", using: :btree
  add_index "widget_entries", ["goal_setting_id"], name: "index_widget_entries_on_goal_setting_id", using: :btree
  add_index "widget_entries", ["user_id"], name: "index_widget_entries_on_user_id", using: :btree

end
