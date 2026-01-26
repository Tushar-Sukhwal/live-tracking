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

ActiveRecord::Schema[8.1].define(version: 2026_01_26_115536) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "company_api_keys", force: :cascade do |t|
    t.string "access_level"
    t.uuid "api_key"
    t.string "company_id"
    t.datetime "created_at", null: false
    t.boolean "is_active"
    t.datetime "updated_at", null: false
  end

  create_table "delivery_boy_api_keys", force: :cascade do |t|
    t.uuid "api_key"
    t.datetime "created_at", null: false
    t.boolean "is_active"
    t.string "tracking_id"
    t.datetime "updated_at", null: false
  end

  create_table "orders", force: :cascade do |t|
    t.string "company_id"
    t.datetime "created_at", null: false
    t.float "customer_lat"
    t.float "customer_long"
    t.string "order_id"
    t.string "order_status"
    t.float "outlet_lat"
    t.float "outlet_long"
    t.string "tracking_id"
    t.string "tracking_status"
    t.datetime "updated_at", null: false
  end
end
