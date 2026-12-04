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

ActiveRecord::Schema[8.0].define(version: 2023_11_10_141928) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "categories", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "categories_packages", id: false, force: :cascade do |t|
    t.bigint "category_id"
    t.bigint "package_id"
    t.index ["category_id"], name: "index_categories_packages_on_category_id"
    t.index ["package_id"], name: "index_categories_packages_on_package_id"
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

  create_table "distributions", force: :cascade do |t|
    t.string "name"
    t.string "url"
    t.string "obs_repo_names"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "issues", force: :cascade do |t|
    t.text "href"
    t.string "name"
    t.string "title"
    t.string "kind"
    t.bigint "patch_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["patch_id"], name: "index_issues_on_patch_id"
  end

  create_table "packages", force: :cascade do |t|
    t.string "name"
    t.string "title"
    t.string "url"
    t.string "summary"
    t.text "description"
    t.string "license"
    t.string "version"
    t.string "release"
    t.string "architectures"
    t.string "source_rpm"
    t.string "size_installed"
    t.string "size_package"
    t.string "build_time"
    t.string "location"
    t.string "repository_revision"
    t.integer "weight", default: 100
    t.boolean "appstream", default: false
    t.bigint "repository_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["repository_id"], name: "index_packages_on_repository_id"
  end

  create_table "patches", force: :cascade do |t|
    t.string "name"
    t.string "kind"
    t.integer "status"
    t.string "title"
    t.string "severity"
    t.text "description"
    t.bigint "package_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["package_id"], name: "index_patches_on_package_id"
  end

  create_table "repositories", force: :cascade do |t|
    t.string "url"
    t.string "type"
    t.string "revision"
    t.bigint "distribution_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["distribution_id"], name: "index_repositories_on_distribution_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
end
