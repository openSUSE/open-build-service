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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_090000) do
  create_table "active_storage_attachments", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "appeals", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "appellant_id", null: false
    t.datetime "created_at", null: false
    t.bigint "decision_id", null: false
    t.text "reason", null: false
    t.datetime "updated_at", null: false
    t.index ["appellant_id"], name: "fk_rails_bd2c76ec6f"
    t.index ["decision_id", "appellant_id"], name: "index_appeals_on_decision_id", unique: true
  end

  create_table "architectures", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.boolean "available", default: false, null: false
    t.string "name", null: false
    t.index ["name"], name: "arch_name_index", unique: true
  end

  create_table "architectures_distributions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "architecture_id"
    t.integer "distribution_id"
  end

  create_table "assignments", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "assignee_id", null: false
    t.integer "assigner_id", null: false
    t.datetime "created_at", null: false
    t.integer "package_id", null: false
    t.datetime "updated_at", null: false
    t.index ["assignee_id"], name: "index_assignments_on_assignee_id"
    t.index ["assigner_id"], name: "index_assignments_on_assigner_id"
    t.index ["package_id"], name: "index_assignments_on_package_id", unique: true
  end

  create_table "attrib_allowed_values", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_type_id", null: false
    t.text "value"
    t.index ["attrib_type_id"], name: "attrib_type_id"
  end

  create_table "attrib_default_values", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_type_id", null: false
    t.integer "position", null: false
    t.text "value", null: false
    t.index ["attrib_type_id"], name: "attrib_type_id"
  end

  create_table "attrib_issues", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_id", null: false
    t.integer "issue_id", null: false
    t.index ["attrib_id", "issue_id"], name: "index_attrib_issues_on_attrib_id_and_issue_id", unique: true
    t.index ["issue_id"], name: "issue_id"
  end

  create_table "attrib_namespace_modifiable_bies", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_namespace_id", null: false
    t.integer "group_id"
    t.integer "user_id"
    t.index ["attrib_namespace_id", "user_id", "group_id"], name: "attrib_namespace_user_role_all_index", unique: true
    t.index ["group_id"], name: "bs_group_id"
    t.index ["user_id"], name: "bs_user_id"
  end

  create_table "attrib_namespaces", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "name", null: false
    t.index ["name"], name: "index_attrib_namespaces_on_name"
  end

  create_table "attrib_type_modifiable_bies", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_type_id", null: false
    t.integer "group_id"
    t.integer "role_id"
    t.integer "user_id"
    t.index ["attrib_type_id", "user_id", "group_id", "role_id"], name: "attrib_type_user_role_all_index", unique: true
    t.index ["group_id"], name: "group_id"
    t.index ["role_id"], name: "role_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "attrib_types", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_namespace_id", null: false
    t.string "description"
    t.boolean "issue_list", default: false, null: false
    t.string "name", null: false
    t.string "type"
    t.integer "value_count"
    t.index ["attrib_namespace_id", "name"], name: "index_attrib_types_on_attrib_namespace_id_and_name", unique: true
    t.index ["name"], name: "index_attrib_types_on_name"
  end

  create_table "attrib_values", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_id", null: false
    t.integer "position", null: false
    t.text "value", null: false
    t.index ["attrib_id"], name: "index_attrib_values_on_attrib_id"
  end

  create_table "attribs", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attrib_type_id", null: false
    t.string "binary"
    t.integer "package_id"
    t.integer "project_id"
    t.index ["attrib_type_id", "package_id", "project_id", "binary"], name: "attribs_index", unique: true
    t.index ["attrib_type_id", "project_id", "package_id", "binary"], name: "attribs_on_proj_and_pack", unique: true
    t.index ["package_id"], name: "index_attribs_on_package_id"
    t.index ["project_id"], name: "index_attribs_on_project_id"
  end

  create_table "backend_infos", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.string "key", null: false
    t.datetime "updated_at"
    t.string "value", null: false
  end

  create_table "backend_packages", primary_key: "package_id", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "changesmd5"
    t.text "error"
    t.string "expandedmd5"
    t.integer "links_to_id"
    t.datetime "maxmtime", precision: nil
    t.string "srcmd5"
    t.datetime "updated_at"
    t.string "verifymd5"
    t.index ["links_to_id"], name: "index_backend_packages_on_links_to_id"
  end

  create_table "binary_releases", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "binary_arch", limit: 64, null: false, collation: "utf8mb3_general_ci"
    t.datetime "binary_buildtime", precision: nil
    t.string "binary_cpeid"
    t.string "binary_disturl"
    t.string "binary_epoch", limit: 64, collation: "utf8mb3_general_ci"
    t.string "binary_id"
    t.string "binary_maintainer"
    t.string "binary_name", null: false
    t.string "binary_release", limit: 64, null: false, collation: "utf8mb3_general_ci"
    t.datetime "binary_releasetime", precision: nil, null: false
    t.string "binary_supportstatus"
    t.string "binary_updateinfo"
    t.string "binary_updateinfo_version"
    t.string "binary_version", limit: 64, null: false, collation: "utf8mb3_general_ci"
    t.string "flavor"
    t.string "medium"
    t.datetime "modify_time", precision: nil
    t.datetime "obsolete_time", precision: nil
    t.bigint "on_medium_id"
    t.column "operation", "enum('added','removed','modified')", default: "added", collation: "utf8mb3_general_ci"
    t.integer "release_package_id"
    t.integer "repository_id", null: false
    t.index ["binary_id"], name: "index_binary_releases_on_binary_id"
    t.index ["binary_name", "binary_arch"], name: "index_binary_releases_on_binary_name_and_binary_arch"
    t.index ["binary_name", "binary_epoch", "binary_version", "binary_release", "binary_arch"], name: "exact_search_index"
    t.index ["binary_updateinfo"], name: "index_binary_releases_on_binary_updateinfo"
    t.index ["medium"], name: "index_binary_releases_on_medium"
    t.index ["release_package_id"], name: "release_package_id"
    t.index ["repository_id", "binary_name"], name: "ra_name_index"
  end

  create_table "blocked_users", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "blocked_id", null: false
    t.integer "blocker_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["blocked_id"], name: "index_blocked_users_on_blocked_id"
    t.index ["blocker_id", "blocked_id"], name: "index_blocked_users_on_blocker_id_and_blocked_id", unique: true
  end

  create_table "bs_request_action_accept_infos", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "bs_request_action_id"
    t.datetime "created_at", precision: nil
    t.string "opackage"
    t.string "oproject"
    t.string "osrcmd5"
    t.string "oxsrcmd5"
    t.string "rev"
    t.string "srcmd5"
    t.string "xsrcmd5"
    t.index ["bs_request_action_id"], name: "bs_request_action_id"
  end

  create_table "bs_request_actions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "bs_request_id"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.string "group_name"
    t.boolean "makeoriginolder", default: false
    t.string "person_name"
    t.string "role"
    t.string "source_package"
    t.integer "source_package_id"
    t.string "source_project"
    t.integer "source_project_id"
    t.string "source_rev"
    t.string "sourceupdate"
    t.string "target_package"
    t.integer "target_package_id"
    t.string "target_project"
    t.integer "target_project_id"
    t.string "target_releaseproject"
    t.string "target_repository", collation: "utf8mb4_bin"
    t.string "type", collation: "utf8mb4_bin"
    t.boolean "updatelink", default: false
    t.index ["bs_request_id", "target_package_id"], name: "index_bs_request_actions_on_bs_request_id_and_target_package_id"
    t.index ["bs_request_id", "target_project_id"], name: "index_bs_request_actions_on_bs_request_id_and_target_project_id"
    t.index ["bs_request_id"], name: "bs_request_id"
    t.index ["comments_count"], name: "index_bs_request_actions_on_comments_count"
    t.index ["source_package"], name: "index_bs_request_actions_on_source_package"
    t.index ["source_package_id"], name: "index_bs_request_actions_on_source_package_id"
    t.index ["source_project"], name: "index_bs_request_actions_on_source_project"
    t.index ["source_project_id"], name: "index_bs_request_actions_on_source_project_id"
    t.index ["target_package"], name: "index_bs_request_actions_on_target_package"
    t.index ["target_package_id"], name: "index_bs_request_actions_on_target_package_id"
    t.index ["target_project"], name: "index_bs_request_actions_on_target_project"
    t.index ["target_project_id"], name: "index_bs_request_actions_on_target_project_id"
    t.index ["type"], name: "index_bs_request_actions_on_type"
  end

  create_table "bs_request_actions_seen_by_users", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "bs_request_action_id", null: false
    t.bigint "user_id", null: false
    t.index ["bs_request_action_id", "user_id"], name: "bs_request_actions_seen_by_users_index"
  end

  create_table "bs_request_counter", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "counter", default: 1
  end

  create_table "bs_requests", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "accept_at", precision: nil
    t.string "approver"
    t.text "comment"
    t.string "commenter"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "creator"
    t.text "description"
    t.integer "number"
    t.column "priority", "enum('critical','important','moderate','low')", default: "moderate"
    t.integer "reviews_count", default: 0, null: false
    t.integer "staging_project_id"
    t.string "state"
    t.integer "status"
    t.integer "superseded_by"
    t.datetime "updated_at", null: false
    t.datetime "updated_when", precision: nil
    t.integer "bs_request_actions_count", default: 0, null: false
    t.index ["bs_request_actions_count"], name: "index_bs_requests_on_bs_request_actions_count"
    t.index ["comments_count"], name: "index_bs_requests_on_comments_count"
    t.index ["created_at"], name: "index_bs_requests_on_created_at"
    t.index ["creator"], name: "index_bs_requests_on_creator"
    t.index ["number"], name: "index_bs_requests_on_number", unique: true
    t.index ["reviews_count"], name: "index_bs_requests_on_reviews_count"
    t.index ["staging_project_id"], name: "index_bs_requests_on_staging_project_id"
    t.index ["state"], name: "index_bs_requests_on_state"
    t.index ["status"], name: "index_bs_requests_on_status"
    t.index ["superseded_by"], name: "index_bs_requests_on_superseded_by"
  end

  create_table "canned_responses", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "content", null: false
    t.datetime "created_at", null: false
    t.integer "decision_type"
    t.integer "package_id"
    t.integer "project_id"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["package_id"], name: "index_canned_responses_on_package_id"
    t.index ["project_id"], name: "index_canned_responses_on_project_id"
    t.index ["user_id"], name: "index_canned_responses_on_user_id"
  end

  create_table "channel_binaries", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "architecture_id"
    t.string "binaryarch"
    t.integer "channel_binary_list_id", null: false
    t.string "name", null: false
    t.string "package"
    t.integer "project_id"
    t.integer "repository_id"
    t.string "superseded_by"
    t.string "supportstatus"
    t.index ["architecture_id"], name: "architecture_id"
    t.index ["channel_binary_list_id"], name: "channel_binary_list_id"
    t.index ["name", "channel_binary_list_id"], name: "index_channel_binaries_on_name_and_channel_binary_list_id"
    t.index ["project_id", "package"], name: "index_channel_binaries_on_project_id_and_package"
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "channel_binary_lists", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "architecture_id"
    t.integer "channel_id", null: false
    t.integer "project_id"
    t.integer "repository_id"
    t.index ["architecture_id"], name: "architecture_id"
    t.index ["channel_id"], name: "channel_id"
    t.index ["project_id"], name: "project_id"
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "channel_targets", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "channel_id", null: false
    t.boolean "disabled", default: false
    t.string "id_template"
    t.string "prefix"
    t.integer "repository_id", null: false
    t.boolean "requires_issue"
    t.index ["channel_id", "repository_id"], name: "index_channel_targets_on_channel_id_and_repository_id", unique: true
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "channels", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.boolean "disabled"
    t.integer "package_id", null: false
    t.index ["package_id"], name: "index_unique", unique: true
  end

  create_table "comment_locks", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "commentable_id", null: false
    t.string "commentable_type", null: false
    t.datetime "created_at", null: false
    t.integer "moderator_id", null: false
    t.datetime "updated_at", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comment_locks_on_commentable_type_and_commentable_id", unique: true
    t.index ["moderator_id"], name: "fk_rails_238113656b"
  end

  create_table "comments", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.text "body"
    t.integer "commentable_id"
    t.string "commentable_type"
    t.datetime "created_at", precision: nil
    t.integer "diff_file_index"
    t.integer "diff_line_number"
    t.datetime "moderated_at"
    t.integer "moderator_id"
    t.integer "parent_id"
    t.string "source_rev"
    t.string "target_rev"
    t.datetime "updated_at"
    t.integer "user_id", null: false
    t.index ["commentable_type", "commentable_id"], name: "index_comments_on_commentable_type_and_commentable_id"
    t.index ["moderator_id"], name: "moderated_comments_fk"
    t.index ["parent_id"], name: "parent_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "commit_activities", id: :integer, charset: "utf8mb4", collation: "utf8mb4_bin", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "count", default: 0, null: false
    t.date "date", null: false
    t.string "package", null: false
    t.string "project", null: false
    t.integer "user_id", null: false
    t.index ["date", "user_id", "project", "package"], name: "unique_activity_day", unique: true
    t.index ["user_id", "date"], name: "index_commit_activities_on_user_id_and_date"
    t.index ["user_id"], name: "index_commit_activities_on_user_id"
  end

  create_table "configurations", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "admin_email", default: "unconfigured@openbuildservice.org", collation: "utf8mb4_bin"
    t.boolean "allow_user_to_create_home_project", default: true
    t.boolean "anonymous", default: true
    t.string "api_url", collation: "utf8mb4_bin"
    t.string "bugzilla_url", collation: "utf8mb4_bin"
    t.boolean "change_password", default: true
    t.integer "cleanup_after_days"
    t.boolean "cleanup_empty_projects", default: true
    t.text "code_of_conduct"
    t.string "contact_name"
    t.string "contact_url"
    t.datetime "created_at", precision: nil
    t.boolean "default_access_disabled", default: false
    t.string "default_tracker", default: "bnc", collation: "utf8mb4_bin"
    t.text "description"
    t.boolean "disable_publish_for_branches", default: true
    t.boolean "disallow_group_creation", default: false
    t.boolean "download_on_demand", default: true
    t.string "download_url", collation: "utf8mb4_bin"
    t.boolean "enforce_project_keys", default: false
    t.boolean "gravatar", default: true
    t.boolean "hide_private_options", default: false
    t.string "http_proxy", collation: "utf8mb4_bin"
    t.string "name", default: "", collation: "utf8mb4_bin"
    t.string "no_proxy", collation: "utf8mb4_bin"
    t.string "obs_url", default: "https://unconfigured.openbuildservice.org", collation: "utf8mb4_bin"
    t.column "registration", "enum('allow','confirmation','deny')", default: "allow"
    t.string "theme", collation: "utf8mb4_bin"
    t.string "title", default: "", collation: "utf8mb4_bin"
    t.string "tos_url"
    t.string "unlisted_projects_filter", default: "^home:.+", collation: "utf8mb4_bin"
    t.string "unlisted_projects_filter_description", default: "home projects", collation: "utf8mb4_bin"
    t.datetime "updated_at"
    t.string "ymp_url", collation: "utf8mb4_bin"
  end

  create_table "data_migrations", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "version"
  end

  create_table "decisions", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "moderator_id", null: false
    t.text "reason", null: false
    t.string "type", default: "DecisionCleared", null: false
    t.datetime "updated_at", null: false
    t.index ["moderator_id"], name: "index_decisions_on_moderator_id"
  end

  create_table "delayed_jobs", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "attempts", default: 0
    t.datetime "failed_at", precision: nil
    t.text "handler", size: :medium, collation: "utf8mb4_bin"
    t.text "last_error"
    t.datetime "locked_at", precision: nil
    t.string "locked_by"
    t.integer "priority", default: 0
    t.string "queue"
    t.datetime "run_at", precision: nil
    t.index ["queue"], name: "index_delayed_jobs_on_queue"
  end

  create_table "disabled_beta_features", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["user_id", "name"], name: "index_disabled_beta_features_on_user_id_and_name", unique: true
  end

  create_table "distribution_icons", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "height"
    t.string "url", null: false
    t.integer "width"
  end

  create_table "distribution_icons_distributions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "distribution_icon_id"
    t.integer "distribution_id"
  end

  create_table "distributions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "link"
    t.string "name", null: false
    t.string "project", null: false
    t.boolean "remote", default: false
    t.string "reponame", null: false
    t.string "repository", null: false
    t.string "vendor", null: false
    t.string "version", null: false
  end

  create_table "distro_release_lifecycles", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date", null: false
    t.bigint "distro_release_id", null: false
    t.string "name", null: false
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["distro_release_id", "name"], name: "index_distro_release_lifecycles_on_distro_release_id_and_name", unique: true
  end

  create_table "distro_release_repository_architectures", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "distro_release_id", null: false
    t.integer "repository_architecture_id", null: false
    t.datetime "updated_at", null: false
    t.index ["distro_release_id", "repository_architecture_id"], name: "idx_on_distro_release_id_repository_architecture_id_0ae46a8884", unique: true
    t.index ["repository_architecture_id"], name: "fk_rails_ecfa08540b"
  end

  create_table "distro_releases", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.bigint "distro_id", null: false
    t.string "name"
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["distro_id", "name"], name: "index_distro_releases_on_distro_id_and_name", unique: true
  end

  create_table "distros", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.datetime "updated_at", null: false
    t.string "url"
    t.bigint "vendor_id", null: false
    t.index ["vendor_id", "name"], name: "index_distros_on_vendor_id_and_name", unique: true
  end

  create_table "download_repositories", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "arch", null: false
    t.string "archfilter"
    t.string "mastersslfingerprint"
    t.string "masterurl"
    t.text "pubkey"
    t.integer "repository_id", null: false
    t.string "repotype"
    t.string "url", null: false
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "event_subscriptions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "bs_request_id"
    t.integer "channel", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.boolean "enabled", default: false
    t.string "eventtype", null: false
    t.integer "group_id"
    t.integer "package_id"
    t.string "receiver_role", null: false
    t.integer "token_id"
    t.datetime "updated_at"
    t.integer "user_id"
    t.integer "workflow_run_id"
    t.index ["bs_request_id"], name: "index_event_subscriptions_on_bs_request_id"
    t.index ["group_id"], name: "index_event_subscriptions_on_group_id"
    t.index ["package_id"], name: "index_event_subscriptions_on_package_id"
    t.index ["token_id"], name: "index_event_subscriptions_on_token_id"
    t.index ["user_id"], name: "index_event_subscriptions_on_user_id"
    t.index ["workflow_run_id"], name: "index_event_subscriptions_on_workflow_run_id"
  end

  create_table "events", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.string "eventtype", null: false
    t.boolean "mails_sent", default: false
    t.text "payload", size: :medium
    t.integer "undone_jobs", default: 0
    t.datetime "updated_at"
    t.index ["created_at"], name: "index_events_on_created_at"
    t.index ["eventtype"], name: "index_events_on_eventtype"
    t.index ["mails_sent"], name: "index_events_on_mails_sent"
  end

  create_table "flags", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "architecture_id"
    t.column "flag", "enum('useforbuild','sourceaccess','binarydownload','debuginfo','build','publish','access','lock')", null: false
    t.integer "package_id"
    t.integer "position", null: false
    t.integer "project_id"
    t.string "repo"
    t.column "status", "enum('enable','disable')", null: false
    t.index ["architecture_id"], name: "architecture_id"
    t.index ["flag"], name: "index_flags_on_flag"
    t.index ["package_id"], name: "index_flags_on_package_id"
    t.index ["project_id"], name: "index_flags_on_project_id"
  end

  create_table "flipper_features", id: :integer, charset: "utf8mb4", collation: "utf8mb4_bin", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "key", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["key"], name: "index_flipper_features_on_key", unique: true
  end

  create_table "flipper_gates", id: :integer, charset: "utf8mb4", collation: "utf8mb4_bin", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "feature_key", null: false
    t.string "key", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.text "value"
    t.index ["feature_key", "key", "value"], name: "index_flipper_gates_on_feature_key_and_key_and_value", unique: true, length: { value: 255 }
  end

  create_table "group_maintainers", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "group_id"
    t.integer "user_id"
    t.index ["group_id"], name: "group_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "groups", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.string "email"
    t.integer "parent_id"
    t.string "title", limit: 200, default: "", null: false
    t.datetime "updated_at"
    t.index ["parent_id"], name: "groups_parent_id_index"
    t.index ["title"], name: "index_groups_on_title"
  end

  create_table "groups_notifications", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "notification_id", null: false
    t.index ["group_id", "notification_id"], name: "index_groups_notifications_on_group_id_and_notification_id"
    t.index ["notification_id", "group_id"], name: "index_groups_notifications_on_notification_id_and_group_id"
  end

  create_table "groups_users", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.boolean "email", default: true
    t.integer "group_id", default: 0, null: false
    t.integer "user_id", default: 0, null: false
    t.boolean "web", default: true
    t.index ["group_id", "user_id"], name: "groups_users_all_index", unique: true
    t.index ["user_id"], name: "user_id"
  end

  create_table "history_elements", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.text "comment"
    t.datetime "created_at", precision: nil, null: false
    t.string "description_extension"
    t.integer "op_object_id", null: false
    t.string "type", null: false
    t.integer "user_id", null: false
    t.index ["created_at"], name: "index_history_elements_on_created_at"
    t.index ["op_object_id", "type"], name: "index_search"
    t.index ["type"], name: "index_history_elements_on_type"
  end

  create_table "incident_counter", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "counter", default: 0
    t.integer "maintenance_db_project_id"
  end

  create_table "incident_updateinfo_counter_values", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "project_id", null: false
    t.datetime "released_at", precision: nil, null: false
    t.integer "updateinfo_counter_id", null: false
    t.integer "value", null: false
    t.index ["project_id"], name: "project_id"
    t.index ["updateinfo_counter_id", "project_id"], name: "uniq_id_index"
  end

  create_table "issue_trackers", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "api_key"
    t.string "description"
    t.boolean "enable_fetch", default: false
    t.datetime "issues_updated", precision: nil, null: false
    t.column "kind", "enum('other','bugzilla','cve','fate','trac','launchpad','sourceforge','github','jira','debbugs')", null: false
    t.text "label", null: false
    t.string "name", null: false
    t.string "password"
    t.boolean "publish_issues", default: true
    t.string "regex", null: false
    t.string "show_url", limit: 8192
    t.string "url", null: false
    t.string "user"
  end

  create_table "issues", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.integer "issue_tracker_id", null: false
    t.string "name", null: false
    t.integer "owner_id"
    t.column "state", "enum('OPEN','CLOSED','UNKNOWN')"
    t.string "summary"
    t.datetime "updated_at"
    t.index ["issue_tracker_id"], name: "issue_tracker_id"
    t.index ["name", "issue_tracker_id"], name: "index_issues_on_name_and_issue_tracker_id"
    t.index ["owner_id"], name: "owner_id"
    t.index ["state"], name: "index_issues_on_state"
  end

  create_table "kiwi_descriptions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "author"
    t.string "contact"
    t.datetime "created_at", precision: nil, null: false
    t.integer "description_type", default: 0
    t.integer "image_id"
    t.string "specification"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["image_id"], name: "index_kiwi_descriptions_on_image_id"
  end

  create_table "kiwi_images", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "md5_last_revision", limit: 32
    t.string "name"
    t.datetime "updated_at", null: false
    t.boolean "use_project_repositories", default: false
  end

  create_table "kiwi_package_groups", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.integer "image_id"
    t.integer "kiwi_type", null: false
    t.string "pattern_type"
    t.string "profiles"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["image_id"], name: "index_kiwi_package_groups_on_image_id"
  end

  create_table "kiwi_packages", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "arch"
    t.boolean "bootdelete"
    t.boolean "bootinclude"
    t.datetime "created_at", precision: nil, null: false
    t.string "name", null: false
    t.integer "package_group_id"
    t.string "replaces"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["package_group_id"], name: "index_kiwi_packages_on_package_group_id"
  end

  create_table "kiwi_preferences", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "image_id"
    t.string "profile", limit: 191
    t.string "type_containerconfig_name"
    t.string "type_containerconfig_tag"
    t.integer "type_image"
    t.string "version"
    t.index ["image_id"], name: "index_kiwi_preferences_on_image_id"
  end

  create_table "kiwi_profiles", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "description", limit: 191, null: false
    t.integer "image_id", null: false
    t.string "name", limit: 191, null: false
    t.boolean "selected", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["image_id"], name: "index_kiwi_profiles_on_image_id"
    t.index ["name", "image_id"], name: "name_once_per_image", unique: true
  end

  create_table "kiwi_repositories", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "alias"
    t.datetime "created_at", precision: nil, null: false
    t.integer "image_id"
    t.boolean "imageinclude"
    t.integer "order"
    t.string "password"
    t.boolean "prefer_license"
    t.integer "priority"
    t.boolean "replaceable"
    t.string "repo_type"
    t.string "source_path"
    t.datetime "updated_at", null: false
    t.string "username"
    t.index ["image_id", "order"], name: "index_kiwi_repositories_on_image_id_and_order", unique: true
    t.index ["image_id"], name: "index_kiwi_repositories_on_image_id"
  end

  create_table "label_globals", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "label_template_global_id", null: false
    t.integer "project_id", null: false
    t.datetime "updated_at", null: false
    t.index ["label_template_global_id"], name: "index_label_globals_on_label_template_global_id"
    t.index ["project_id", "label_template_global_id"], name: "index_label_globals_on_project_and_label_template_global", unique: true
    t.index ["project_id"], name: "index_label_globals_on_project_id"
  end

  create_table "label_template_globals", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
  end

  create_table "label_templates", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.string "color", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "project_id", null: false
    t.datetime "updated_at", null: false
    t.index ["project_id"], name: "index_label_templates_on_project_id"
  end

  create_table "labels", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "label_template_id", null: false
    t.integer "labelable_id", null: false
    t.string "labelable_type", null: false
    t.datetime "updated_at", null: false
    t.index ["label_template_id"], name: "index_labels_on_label_template_id"
    t.index ["labelable_type", "labelable_id", "label_template_id"], name: "index_labels_on_labelable_and_label_template", unique: true
  end

  create_table "linked_projects", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "db_project_id", null: false
    t.integer "linked_db_project_id"
    t.string "linked_remote_project_name"
    t.integer "position"
    t.column "vrevmode", "enum('standard','unextend','extend')", default: "standard"
    t.index ["db_project_id", "linked_db_project_id"], name: "linked_projects_index", unique: true
  end

  create_table "maintained_projects", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "maintenance_project_id", null: false
    t.integer "project_id", null: false
    t.index ["maintenance_project_id"], name: "maintenance_project_id"
    t.index ["project_id", "maintenance_project_id"], name: "uniq_index", unique: true
  end

  create_table "maintenance_incidents", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "db_project_id"
    t.integer "incident_id"
    t.integer "maintenance_db_project_id"
    t.datetime "released_at", precision: nil
    t.string "updateinfo_id"
    t.index ["db_project_id"], name: "index_maintenance_incidents_on_db_project_id"
    t.index ["maintenance_db_project_id"], name: "index_maintenance_incidents_on_maintenance_db_project_id"
  end

  create_table "notifications", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "bs_request_oldstate"
    t.string "bs_request_state"
    t.datetime "created_at", precision: nil, null: false
    t.boolean "delivered", default: false
    t.text "event_payload", size: :medium, null: false
    t.string "event_type", null: false
    t.datetime "last_seen_at", precision: nil
    t.integer "notifiable_id"
    t.string "notifiable_type"
    t.boolean "rss", default: false
    t.integer "subscriber_id"
    t.string "subscriber_type"
    t.string "subscription_receiver_role", null: false
    t.string "title"
    t.string "type"
    t.datetime "updated_at", null: false
    t.boolean "web", default: false
    t.index ["created_at"], name: "index_notifications_on_created_at"
    t.index ["delivered"], name: "index_notifications_on_delivered"
    t.index ["event_type"], name: "index_notifications_on_event_type"
    t.index ["notifiable_type", "notifiable_id"], name: "index_notifications_on_notifiable_type_and_notifiable_id"
    t.index ["rss"], name: "index_notifications_on_rss"
    t.index ["subscriber_type", "subscriber_id"], name: "index_notifications_on_subscriber_type_and_subscriber_id"
    t.index ["type"], name: "index_notifications_on_type"
    t.index ["web"], name: "index_notifications_on_web"
  end

  create_table "notified_projects", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "notification_id", null: false
    t.integer "project_id", null: false
    t.index ["notification_id", "project_id"], name: "index_notified_projects_on_notification_id_and_project_id", unique: true
    t.index ["notification_id"], name: "index_notified_projects_on_notification_id"
    t.index ["project_id"], name: "index_notified_projects_on_project_id"
  end

  create_table "package_issues", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.column "change", "enum('added','deleted','changed','kept')", collation: "utf8mb3_general_ci"
    t.integer "issue_id", null: false
    t.integer "package_id", null: false
    t.index ["issue_id"], name: "index_package_issues_on_issue_id"
    t.index ["package_id", "issue_id"], name: "index_package_issues_on_package_id_and_issue_id"
  end

  create_table "package_kinds", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.column "kind", "enum('patchinfo','aggregate','link','channel','product')", null: false
    t.integer "package_id"
    t.index ["package_id"], name: "index_package_kinds_on_package_id"
  end

  create_table "package_versions", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "package_id", null: false
    t.string "type", null: false
    t.datetime "updated_at", null: false
    t.string "version", null: false
    t.index ["package_id"], name: "index_package_versions_on_package_id"
  end

  create_table "packages", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.float "activity_index", default: 100.0
    t.boolean "anitya_ignore", default: false, null: false
    t.string "bcntsynctag"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.boolean "delta", default: true, null: false
    t.text "description"
    t.integer "develpackage_id"
    t.integer "kiwi_image_id"
    t.string "name", limit: 200, null: false, collation: "utf8mb4_bin"
    t.integer "project_id", null: false
    t.string "releasename", collation: "utf8mb4_bin"
    t.string "report_bug_url", limit: 8192
    t.string "scmsync"
    t.string "title"
    t.datetime "updated_at"
    t.string "url"
    t.index ["comments_count"], name: "index_packages_on_comments_count"
    t.index ["develpackage_id"], name: "devel_package_id_index"
    t.index ["kiwi_image_id"], name: "index_packages_on_kiwi_image_id"
    t.index ["project_id", "name"], name: "packages_all_index", unique: true
  end

  create_table "path_elements", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.column "kind", "enum('standard','hostsystem')", default: "standard"
    t.integer "parent_id", null: false
    t.integer "position", null: false
    t.integer "repository_id", null: false
    t.index ["parent_id", "repository_id", "kind"], name: "parent_repository_index", unique: true
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "product_channels", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "channel_id", null: false
    t.integer "product_id", null: false
    t.index ["channel_id", "product_id"], name: "index_product_channels_on_channel_id_and_product_id", unique: true
    t.index ["product_id"], name: "product_id"
  end

  create_table "product_media", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "arch_filter_id"
    t.string "name"
    t.integer "product_id"
    t.integer "repository_id"
    t.index ["arch_filter_id"], name: "index_product_media_on_arch_filter_id"
    t.index ["name"], name: "index_product_media_on_name"
    t.index ["product_id", "repository_id", "name", "arch_filter_id"], name: "index_unique", unique: true
    t.index ["product_id"], name: "index_product_media_on_product_id"
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "product_update_repositories", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "arch_filter_id"
    t.integer "product_id"
    t.integer "repository_id"
    t.index ["arch_filter_id"], name: "index_product_update_repositories_on_arch_filter_id"
    t.index ["product_id", "repository_id", "arch_filter_id"], name: "index_unique", unique: true
    t.index ["product_id"], name: "index_product_update_repositories_on_product_id"
    t.index ["repository_id"], name: "repository_id"
  end

  create_table "products", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "baseversion"
    t.string "cpe"
    t.string "name", null: false
    t.integer "package_id", null: false
    t.string "patchlevel"
    t.string "release"
    t.string "version"
    t.index ["name", "package_id"], name: "index_products_on_name_and_package_id", unique: true
    t.index ["package_id"], name: "package_id"
  end

  create_table "project_log_entries", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.text "additional_info", size: :medium
    t.integer "bs_request_id"
    t.datetime "datetime", precision: nil
    t.string "event_type"
    t.string "package_name"
    t.integer "project_id"
    t.string "user_name"
    t.index ["bs_request_id"], name: "index_project_log_entries_on_bs_request_id"
    t.index ["datetime"], name: "index_project_log_entries_on_datetime"
    t.index ["event_type"], name: "index_project_log_entries_on_event_type"
    t.index ["package_name"], name: "index_project_log_entries_on_package_name"
    t.index ["project_id", "event_type"], name: "index_project_log_entries_on_project_id_and_event_type"
    t.index ["project_id"], name: "project_id"
    t.index ["user_name"], name: "index_project_log_entries_on_user_name"
  end

  create_table "projects", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "anitya_distribution_name"
    t.datetime "anitya_distribution_synced_at"
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.boolean "delta", default: true, null: false
    t.text "description"
    t.integer "develproject_id"
    t.column "kind", "enum('standard','maintenance','maintenance_incident','maintenance_release')", default: "standard"
    t.string "name", limit: 200, null: false, collation: "utf8mb4_bin"
    t.string "remoteproject"
    t.string "remoteurl"
    t.string "report_bug_url", limit: 8192
    t.string "required_checks"
    t.text "scmsync"
    t.integer "staging_workflow_id"
    t.string "title"
    t.datetime "updated_at"
    t.string "url"
    t.boolean "anitya_prerelease", default: false, null: false
    t.index ["comments_count"], name: "index_projects_on_comments_count"
    t.index ["develproject_id"], name: "devel_project_id_index"
    t.index ["name"], name: "projects_name_index", unique: true
    t.index ["staging_workflow_id"], name: "index_projects_on_staging_workflow_id"
  end

  create_table "relationships", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "group_id"
    t.integer "package_id"
    t.integer "project_id"
    t.integer "role_id", null: false
    t.integer "user_id"
    t.index ["group_id"], name: "group_id"
    t.index ["package_id", "role_id", "group_id"], name: "index_relationships_on_package_id_and_role_id_and_group_id", unique: true
    t.index ["package_id", "role_id", "user_id"], name: "index_relationships_on_package_id_and_role_id_and_user_id", unique: true
    t.index ["project_id", "role_id", "group_id"], name: "index_relationships_on_project_id_and_role_id_and_group_id", unique: true
    t.index ["project_id", "role_id", "user_id"], name: "index_relationships_on_project_id_and_role_id_and_user_id", unique: true
    t.index ["role_id"], name: "role_id"
    t.index ["user_id"], name: "user_id"
  end

  create_table "release_targets", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "repository_id", null: false
    t.integer "target_repository_id", null: false
    t.column "trigger", "enum('manual','allsucceeded','maintenance','obsgendiff')"
    t.index ["repository_id"], name: "repository_id_index"
    t.index ["target_repository_id"], name: "index_release_targets_on_target_repository_id"
  end

  create_table "reports", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "category", default: 99
    t.integer "comments_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.bigint "decision_id"
    t.text "reason"
    t.integer "reportable_id"
    t.string "reportable_type"
    t.integer "reporter_id", null: false
    t.datetime "updated_at", null: false
    t.index ["comments_count"], name: "index_reports_on_comments_count"
    t.index ["decision_id"], name: "index_reports_on_decision_id"
    t.index ["reportable_type", "reportable_id"], name: "index_reports_on_reportable"
    t.index ["reporter_id"], name: "index_reports_on_reporter_id"
  end

  create_table "repositories", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.column "block", "enum('all','local','never')"
    t.integer "db_project_id", null: false
    t.integer "hostsystem_id"
    t.column "linkedbuild", "enum('off','localdep','all','alldirect','alldirect_or_localdep')"
    t.string "name", null: false, collation: "utf8mb4_bin"
    t.column "rebuild", "enum('transitive','direct','local')"
    t.string "remote_project_name", default: "", null: false, collation: "utf8mb4_bin"
    t.string "required_checks"
    t.index ["db_project_id", "name", "remote_project_name"], name: "projects_name_index", unique: true
    t.index ["hostsystem_id"], name: "hostsystem_id"
    t.index ["remote_project_name"], name: "remote_project_name_index"
  end

  create_table "repository_architectures", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "architecture_id", null: false
    t.boolean "important", default: false, null: false
    t.integer "position", default: 0, null: false
    t.integer "repository_id", null: false
    t.string "required_checks"
    t.index ["architecture_id"], name: "architecture_id"
    t.index ["repository_id", "architecture_id"], name: "arch_repo_index", unique: true
  end

  create_table "reviews", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "bs_request_id"
    t.string "by_group"
    t.string "by_package"
    t.string "by_project"
    t.string "by_user"
    t.datetime "changed_state_at", precision: nil
    t.datetime "created_at", precision: nil, null: false
    t.string "creator"
    t.integer "group_id"
    t.integer "package_id"
    t.integer "project_id"
    t.text "reason"
    t.integer "review_id"
    t.string "reviewer"
    t.string "state"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["bs_request_id"], name: "bs_request_id"
    t.index ["by_group"], name: "index_reviews_on_by_group"
    t.index ["by_package", "by_project"], name: "index_reviews_on_by_package_and_by_project"
    t.index ["by_project"], name: "index_reviews_on_by_project"
    t.index ["by_user"], name: "index_reviews_on_by_user"
    t.index ["creator"], name: "index_reviews_on_creator"
    t.index ["group_id"], name: "index_reviews_on_group_id"
    t.index ["package_id"], name: "index_reviews_on_package_id"
    t.index ["project_id"], name: "index_reviews_on_project_id"
    t.index ["review_id"], name: "index_reviews_on_review_id"
    t.index ["reviewer"], name: "index_reviews_on_reviewer"
    t.index ["state", "by_group"], name: "index_reviews_on_state_and_by_group"
    t.index ["state", "by_project"], name: "index_reviews_on_state_and_by_project"
    t.index ["state", "by_user"], name: "index_reviews_on_state_and_by_user"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "roles", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.boolean "global", default: false
    t.integer "parent_id"
    t.string "title", limit: 100, default: "", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "roles_parent_id_index"
  end

  create_table "roles_static_permissions", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "role_id", default: 0, null: false
    t.integer "static_permission_id", default: 0, null: false
    t.index ["role_id"], name: "role_id"
    t.index ["static_permission_id", "role_id"], name: "roles_static_permissions_all_index", unique: true
  end

  create_table "roles_users", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.integer "role_id", default: 0, null: false
    t.integer "user_id", default: 0, null: false
    t.index ["role_id"], name: "role_id"
    t.index ["user_id", "role_id"], name: "roles_users_all_index", unique: true
  end

  create_table "scm_status_reports", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "request_parameters", size: :long
    t.text "response_body", size: :long
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.integer "workflow_run_id"
  end

  create_table "sessions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil
    t.text "data"
    t.string "session_id", null: false
    t.datetime "updated_at"
    t.index ["session_id"], name: "index_sessions_on_session_id"
    t.index ["updated_at"], name: "index_sessions_on_updated_at"
  end

  create_table "staging_request_exclusions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "bs_request_id", null: false
    t.datetime "created_at", precision: nil, null: false
    t.string "description"
    t.integer "number"
    t.integer "staging_workflow_id", null: false
    t.datetime "updated_at", precision: nil, null: false
    t.index ["bs_request_id"], name: "index_staging_request_exclusions_on_bs_request_id"
    t.index ["staging_workflow_id"], name: "index_staging_request_exclusions_on_staging_workflow_id"
  end

  create_table "staging_workflows", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.integer "managers_group_id"
    t.integer "project_id"
    t.datetime "updated_at", precision: nil, null: false
    t.index ["managers_group_id"], name: "index_staging_workflows_on_managers_group_id"
    t.index ["project_id"], name: "index_staging_workflows_on_project_id", unique: true
  end

  create_table "static_permissions", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "title", limit: 200, default: "", null: false
    t.index ["title"], name: "static_permissions_title_index", unique: true
  end

  create_table "status_checks", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.datetime "created_at", precision: nil, null: false
    t.string "name"
    t.string "short_description"
    t.string "state"
    t.integer "status_reports_id"
    t.datetime "updated_at", precision: nil, null: false
    t.string "url"
    t.index ["status_reports_id"], name: "index_status_checks_on_status_reports_id"
  end

  create_table "status_histories", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "key"
    t.integer "time"
    t.float "value", null: false
    t.index ["key"], name: "index_status_histories_on_key"
    t.index ["time", "key"], name: "index_status_histories_on_time_and_key"
  end

  create_table "status_message_acknowledgements", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "status_message_id"
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["status_message_id"], name: "index_status_message_acknowledgements_on_status_message_id"
    t.index ["user_id"], name: "index_status_message_acknowledgements_on_user_id"
  end

  create_table "status_messages", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "communication_scope", default: 0
    t.datetime "created_at", precision: nil
    t.text "message"
    t.integer "severity"
    t.integer "user_id"
    t.index ["created_at"], name: "index_status_messages_on_created_at"
    t.index ["user_id"], name: "user"
  end

  create_table "status_reports", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "checkable_id"
    t.string "checkable_type", limit: 191
    t.datetime "created_at", precision: nil, null: false
    t.datetime "updated_at", precision: nil, null: false
    t.string "uuid"
    t.index ["checkable_type", "checkable_id"], name: "index_status_reports_on_checkable_type_and_checkable_id"
  end

  create_table "tokens", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.string "description", limit: 64, default: ""
    t.boolean "enabled", default: true, null: false
    t.integer "executor_id", null: false
    t.integer "package_id"
    t.string "scm_token"
    t.string "string"
    t.datetime "triggered_at", precision: nil
    t.string "type"
    t.string "workflow_configuration_path", default: ".obs/workflows.yml"
    t.string "workflow_configuration_url", limit: 8192
    t.index ["enabled"], name: "index_tokens_on_enabled"
    t.index ["executor_id"], name: "user_id"
    t.index ["package_id"], name: "package_id"
    t.index ["scm_token"], name: "index_tokens_on_scm_token"
    t.index ["string"], name: "index_tokens_on_string", unique: true
  end

  create_table "updateinfo_counters", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.integer "counter", default: 0
    t.integer "day"
    t.integer "maintenance_db_project_id"
    t.integer "month"
    t.integer "year"
  end

  create_table "user_ssh_keys", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "title", null: false
    t.text "public_key", null: false
    t.string "fingerprint", null: false
    t.datetime "last_used_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "fingerprint"], name: "index_user_ssh_keys_on_user_id_and_fingerprint", unique: true
  end

  create_table "users", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", options: "ENGINE=InnoDB ROW_FORMAT=DYNAMIC", force: :cascade do |t|
    t.text "adminnote"
    t.string "biography", default: ""
    t.boolean "censored", default: false, null: false
    t.integer "color_theme", default: 0, null: false
    t.datetime "created_at", precision: nil
    t.string "deprecated_password", collation: "utf8mb4_bin"
    t.string "deprecated_password_hash_type", collation: "utf8mb4_bin"
    t.string "deprecated_password_salt", collation: "utf8mb4_bin"
    t.string "email", limit: 200, default: "", null: false
    t.boolean "ignore_auth_services", default: false
    t.boolean "in_beta", default: false
    t.boolean "in_rollout", default: true
    t.datetime "last_logged_in_at", precision: nil
    t.text "login", collation: "utf8mb4_bin"
    t.integer "login_failure_count", default: 0, null: false
    t.integer "owner_id"
    t.string "password_digest", collation: "utf8mb4_bin"
    t.string "realname", limit: 200, default: "", null: false
    t.string "rss_secret", limit: 200
    t.column "state", "enum('unconfirmed','confirmed','locked','deleted','subaccount')", default: "unconfirmed"
    t.datetime "updated_at"
    t.index ["censored"], name: "index_users_on_censored"
    t.index ["deprecated_password"], name: "users_password_index"
    t.index ["in_beta"], name: "index_users_on_in_beta"
    t.index ["in_rollout"], name: "index_users_on_in_rollout"
    t.index ["login"], name: "users_login_index", unique: true, length: 255
    t.index ["rss_secret"], name: "index_users_on_rss_secret", unique: true
    t.index ["state"], name: "index_users_on_state"
  end

  create_table "vendors", charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.string "name"
    t.integer "project_id", null: false
    t.datetime "updated_at", null: false
    t.string "url"
    t.index ["project_id"], name: "index_vendors_on_project_id", unique: true
  end

  create_table "versions", charset: "utf8mb4", collation: "utf8mb4_general_ci", force: :cascade do |t|
    t.datetime "created_at"
    t.string "event", null: false
    t.bigint "item_id", null: false
    t.string "item_type", limit: 191, null: false
    t.text "object", size: :long
    t.text "object_changes", size: :long
    t.string "whodunnit"
    t.index ["item_type", "item_id"], name: "index_versions_on_item_type_and_item_id"
  end

  create_table "watched_items", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.integer "watchable_id", null: false
    t.string "watchable_type", null: false
    t.index ["user_id"], name: "index_watched_items_on_user_id"
    t.index ["watchable_type", "watchable_id", "user_id"], name: "index_watched_items_on_type_id_and_user_id", unique: true
    t.index ["watchable_type", "watchable_id"], name: "index_watched_items_on_watchable"
  end

  create_table "workflow_artifacts_per_steps", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.text "artifacts"
    t.datetime "created_at", null: false
    t.string "step"
    t.datetime "updated_at", null: false
    t.integer "workflow_run_id", null: false
    t.index ["workflow_run_id"], name: "index_workflow_artifacts_per_steps_on_workflow_run_id"
  end

  create_table "workflow_runs", id: :integer, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_source_name"
    t.string "generic_event_type"
    t.string "hook_action"
    t.string "hook_event"
    t.string "repository_name"
    t.string "repository_owner"
    t.text "request_headers", null: false
    t.text "request_payload", size: :long, null: false
    t.text "response_body"
    t.string "response_url"
    t.string "scm_vendor"
    t.integer "status", limit: 1, default: 0, null: false
    t.integer "token_id", null: false
    t.datetime "updated_at", null: false
    t.text "workflow_configuration"
    t.string "workflow_configuration_path"
    t.string "workflow_configuration_url"
    t.index ["token_id"], name: "index_workflow_runs_on_token_id"
  end

  create_table "workflow_token_groups", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "group_id", null: false
    t.bigint "token_id", null: false
    t.index ["group_id"], name: "index_workflow_token_groups_on_group_id"
    t.index ["token_id"], name: "index_workflow_token_groups_on_token_id"
  end

  create_table "workflow_token_users", id: false, charset: "utf8mb4", collation: "utf8mb4_unicode_ci", force: :cascade do |t|
    t.bigint "token_id", null: false
    t.bigint "user_id", null: false
    t.index ["token_id"], name: "index_workflow_token_users_on_token_id"
    t.index ["user_id"], name: "index_workflow_token_users_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "appeals", "decisions"
  add_foreign_key "appeals", "users", column: "appellant_id"
  add_foreign_key "assignments", "packages"
  add_foreign_key "assignments", "users", column: "assignee_id"
  add_foreign_key "assignments", "users", column: "assigner_id"
  add_foreign_key "attrib_allowed_values", "attrib_types", name: "attrib_allowed_values_ibfk_1"
  add_foreign_key "attrib_default_values", "attrib_types", name: "attrib_default_values_ibfk_1"
  add_foreign_key "attrib_issues", "attribs", name: "attrib_issues_ibfk_1"
  add_foreign_key "attrib_issues", "issues", name: "attrib_issues_ibfk_2"
  add_foreign_key "attrib_namespace_modifiable_bies", "attrib_namespaces", name: "attrib_namespace_modifiable_bies_ibfk_1"
  add_foreign_key "attrib_namespace_modifiable_bies", "groups", name: "attrib_namespace_modifiable_bies_ibfk_5"
  add_foreign_key "attrib_namespace_modifiable_bies", "users", name: "attrib_namespace_modifiable_bies_ibfk_4"
  add_foreign_key "attrib_type_modifiable_bies", "groups", name: "attrib_type_modifiable_bies_ibfk_2"
  add_foreign_key "attrib_type_modifiable_bies", "roles", name: "attrib_type_modifiable_bies_ibfk_3"
  add_foreign_key "attrib_type_modifiable_bies", "users", name: "attrib_type_modifiable_bies_ibfk_1"
  add_foreign_key "attrib_types", "attrib_namespaces", name: "attrib_types_ibfk_1"
  add_foreign_key "attrib_values", "attribs", on_delete: :cascade
  add_foreign_key "attribs", "attrib_types", name: "attribs_ibfk_1"
  add_foreign_key "attribs", "packages", name: "attribs_ibfk_2"
  add_foreign_key "attribs", "projects", name: "attribs_ibfk_3"
  add_foreign_key "backend_packages", "packages", column: "links_to_id", name: "backend_packages_ibfk_2"
  add_foreign_key "backend_packages", "packages", name: "backend_packages_ibfk_1"
  add_foreign_key "binary_releases", "packages", column: "release_package_id", name: "binary_releases_ibfk_2"
  add_foreign_key "binary_releases", "repositories", name: "binary_releases_ibfk_1"
  add_foreign_key "blocked_users", "users", column: "blocked_id"
  add_foreign_key "blocked_users", "users", column: "blocker_id"
  add_foreign_key "bs_request_action_accept_infos", "bs_request_actions", name: "bs_request_action_accept_infos_ibfk_1"
  add_foreign_key "bs_request_actions", "bs_requests", name: "bs_request_actions_ibfk_1"
  add_foreign_key "canned_responses", "packages", on_delete: :nullify
  add_foreign_key "canned_responses", "projects", on_delete: :nullify
  add_foreign_key "canned_responses", "users"
  add_foreign_key "channel_binaries", "architectures", name: "channel_binaries_ibfk_4"
  add_foreign_key "channel_binaries", "channel_binary_lists", name: "channel_binaries_ibfk_1"
  add_foreign_key "channel_binaries", "projects", name: "channel_binaries_ibfk_2"
  add_foreign_key "channel_binaries", "repositories", name: "channel_binaries_ibfk_3"
  add_foreign_key "channel_binary_lists", "architectures", name: "channel_binary_lists_ibfk_4"
  add_foreign_key "channel_binary_lists", "channels", name: "channel_binary_lists_ibfk_1"
  add_foreign_key "channel_binary_lists", "projects", name: "channel_binary_lists_ibfk_2"
  add_foreign_key "channel_binary_lists", "repositories", name: "channel_binary_lists_ibfk_3"
  add_foreign_key "channel_targets", "channels", name: "channel_targets_ibfk_1"
  add_foreign_key "channel_targets", "repositories", name: "channel_targets_ibfk_2"
  add_foreign_key "channels", "packages", name: "channels_ibfk_1"
  add_foreign_key "comment_locks", "users", column: "moderator_id"
  add_foreign_key "comments", "comments", column: "parent_id", name: "comments_ibfk_4"
  add_foreign_key "comments", "users", column: "moderator_id", name: "moderated_comments_fk"
  add_foreign_key "comments", "users", name: "comments_ibfk_1"
  add_foreign_key "decisions", "users", column: "moderator_id"
  add_foreign_key "distro_release_lifecycles", "distro_releases"
  add_foreign_key "distro_release_repository_architectures", "distro_releases"
  add_foreign_key "distro_release_repository_architectures", "repository_architectures"
  add_foreign_key "distro_releases", "distros"
  add_foreign_key "distros", "vendors"
  add_foreign_key "download_repositories", "repositories", name: "download_repositories_ibfk_1"
  add_foreign_key "event_subscriptions", "bs_requests"
  add_foreign_key "flags", "architectures", name: "flags_ibfk_3"
  add_foreign_key "flags", "packages", name: "flags_ibfk_5"
  add_foreign_key "flags", "projects", name: "flags_ibfk_4"
  add_foreign_key "group_maintainers", "groups", name: "group_maintainers_ibfk_1"
  add_foreign_key "group_maintainers", "users", name: "group_maintainers_ibfk_2"
  add_foreign_key "groups_users", "groups", name: "groups_users_ibfk_1"
  add_foreign_key "groups_users", "users", name: "groups_users_ibfk_2"
  add_foreign_key "incident_updateinfo_counter_values", "projects", name: "incident_updateinfo_counter_values_ibfk_1"
  add_foreign_key "issues", "issue_trackers", name: "issues_ibfk_2"
  add_foreign_key "issues", "users", column: "owner_id", name: "issues_ibfk_1"
  add_foreign_key "kiwi_package_groups", "kiwi_images", column: "image_id"
  add_foreign_key "kiwi_packages", "kiwi_package_groups", column: "package_group_id"
  add_foreign_key "label_globals", "label_template_globals"
  add_foreign_key "label_globals", "projects"
  add_foreign_key "label_templates", "projects"
  add_foreign_key "labels", "label_templates"
  add_foreign_key "maintained_projects", "projects", column: "maintenance_project_id", name: "maintained_projects_ibfk_2"
  add_foreign_key "maintained_projects", "projects", name: "maintained_projects_ibfk_1"
  add_foreign_key "package_issues", "issues", name: "package_issues_ibfk_2"
  add_foreign_key "package_issues", "packages", name: "package_issues_ibfk_1"
  add_foreign_key "package_kinds", "packages", name: "package_kinds_ibfk_1"
  add_foreign_key "package_versions", "packages"
  add_foreign_key "packages", "kiwi_images"
  add_foreign_key "packages", "packages", column: "develpackage_id", name: "packages_ibfk_3"
  add_foreign_key "packages", "projects", name: "packages_ibfk_4"
  add_foreign_key "path_elements", "repositories", column: "parent_id", name: "path_elements_ibfk_1"
  add_foreign_key "path_elements", "repositories", name: "path_elements_ibfk_2"
  add_foreign_key "product_channels", "channels", name: "product_channels_ibfk_1"
  add_foreign_key "product_channels", "products", name: "product_channels_ibfk_2"
  add_foreign_key "product_media", "architectures", column: "arch_filter_id", name: "product_media_ibfk_3"
  add_foreign_key "product_media", "products", name: "product_media_ibfk_1"
  add_foreign_key "product_media", "repositories", name: "product_media_ibfk_2"
  add_foreign_key "product_update_repositories", "architectures", column: "arch_filter_id", name: "product_update_repositories_ibfk_3"
  add_foreign_key "product_update_repositories", "products", name: "product_update_repositories_ibfk_1"
  add_foreign_key "product_update_repositories", "repositories", name: "product_update_repositories_ibfk_2"
  add_foreign_key "products", "packages", name: "products_ibfk_1"
  add_foreign_key "project_log_entries", "projects", name: "project_log_entries_ibfk_1"
  add_foreign_key "relationships", "groups", name: "relationships_ibfk_3"
  add_foreign_key "relationships", "packages", name: "relationships_ibfk_5"
  add_foreign_key "relationships", "projects", name: "relationships_ibfk_4"
  add_foreign_key "relationships", "roles", name: "relationships_ibfk_1"
  add_foreign_key "relationships", "users", name: "relationships_ibfk_2"
  add_foreign_key "release_targets", "repositories", column: "target_repository_id", name: "release_targets_ibfk_2"
  add_foreign_key "release_targets", "repositories", name: "release_targets_ibfk_1"
  add_foreign_key "reports", "decisions", on_delete: :nullify
  add_foreign_key "reports", "users", column: "reporter_id"
  add_foreign_key "repositories", "projects", column: "db_project_id", name: "repositories_ibfk_1"
  add_foreign_key "repositories", "repositories", column: "hostsystem_id", name: "repositories_ibfk_2"
  add_foreign_key "repository_architectures", "architectures", name: "repository_architectures_ibfk_2"
  add_foreign_key "repository_architectures", "repositories", name: "repository_architectures_ibfk_1"
  add_foreign_key "reviews", "bs_requests", name: "reviews_ibfk_1"
  add_foreign_key "reviews", "reviews"
  add_foreign_key "roles", "roles", column: "parent_id", name: "roles_ibfk_1"
  add_foreign_key "roles_static_permissions", "roles", name: "roles_static_permissions_ibfk_1"
  add_foreign_key "roles_static_permissions", "static_permissions", name: "roles_static_permissions_ibfk_2"
  add_foreign_key "roles_users", "roles", name: "roles_users_ibfk_2"
  add_foreign_key "roles_users", "users", name: "roles_users_ibfk_1"
  add_foreign_key "status_checks", "status_reports", column: "status_reports_id"
  add_foreign_key "tokens", "packages", name: "tokens_ibfk_2"
  add_foreign_key "tokens", "users", column: "executor_id", name: "tokens_ibfk_1"
  add_foreign_key "user_ssh_keys", "users"
  add_foreign_key "vendors", "projects"
end
