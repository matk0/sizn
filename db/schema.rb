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

ActiveRecord::Schema[8.0].define(version: 2025_07_12_104539) do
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

  create_table "foods", force: :cascade do |t|
    t.string "name"
    t.string "kind"
    t.text "harvest_months", default: "[]"
    t.text "storage_months", default: "[]"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image"
  end

  create_table "interest_matches", force: :cascade do |t|
    t.bigint "buyer_interest_id", null: false
    t.bigint "seller_interest_id", null: false
    t.datetime "matched_at"
    t.integer "status", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["buyer_interest_id", "seller_interest_id"], name: "index_interest_matches_unique_pair", unique: true
    t.index ["buyer_interest_id"], name: "index_interest_matches_on_buyer_interest_id"
    t.index ["matched_at"], name: "index_interest_matches_on_matched_at"
    t.index ["seller_interest_id"], name: "index_interest_matches_on_seller_interest_id"
    t.index ["status"], name: "index_interest_matches_on_status"
  end

  create_table "interests", force: :cascade do |t|
    t.bigint "food_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "interest_type", default: 0, null: false
    t.index ["food_id"], name: "index_interests_on_food_id"
    t.index ["interest_type"], name: "index_interests_on_interest_type"
    t.index ["user_id"], name: "index_interests_on_user_id"
  end

  create_table "store_items", force: :cascade do |t|
    t.bigint "store_id", null: false
    t.bigint "food_id", null: false
    t.decimal "quantity", precision: 10, scale: 2, null: false
    t.decimal "unit_price", precision: 10, scale: 2, null: false
    t.integer "price_unit", null: false
    t.boolean "is_available", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["food_id"], name: "index_store_items_on_food_id"
    t.index ["store_id", "food_id"], name: "index_store_items_on_store_id_and_food_id", unique: true
    t.index ["store_id"], name: "index_store_items_on_store_id"
  end

  create_table "stores", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name", null: false
    t.text "description"
    t.boolean "is_active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "phone"
    t.string "address"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.index ["user_id"], name: "index_stores_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.string "phone"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "gdpr_consent", default: false, null: false
    t.datetime "gdpr_consent_date"
    t.boolean "marketing_consent", default: false, null: false
    t.datetime "data_retention_date"
    t.datetime "anonymized_at"
    t.text "address"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.integer "travel_radius", default: 20, null: false, comment: "Travel radius in kilometers"
    t.index ["data_retention_date"], name: "index_users_on_data_retention_date"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["gdpr_consent"], name: "index_users_on_gdpr_consent"
    t.index ["latitude", "longitude"], name: "index_users_on_latitude_and_longitude"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["travel_radius"], name: "index_users_on_travel_radius"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "interest_matches", "interests", column: "buyer_interest_id"
  add_foreign_key "interest_matches", "interests", column: "seller_interest_id"
  add_foreign_key "interests", "foods"
  add_foreign_key "interests", "users"
  add_foreign_key "store_items", "foods"
  add_foreign_key "store_items", "stores"
  add_foreign_key "stores", "users"
end
