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

ActiveRecord::Schema[8.1].define(version: 2026_12_03_000001) do
  create_table "admin_users", force: :cascade do |t|
    t.string "username", null: false
    t.string "display_name"
    t.string "password_digest", null: false
    t.string "role", default: "regular", null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["username"], name: "index_admin_users_on_username", unique: true
  end

  create_table "barcodes", force: :cascade do |t|
    t.integer "product_id", null: false
    t.string "code", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "price", precision: 10, scale: 2
    t.string "label"
    t.integer "units", default: 1, null: false
    t.index ["code"], name: "index_barcodes_on_code", unique: true
    t.index ["product_id"], name: "index_barcodes_on_product_id"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.string "category", default: "عام", null: false
    t.decimal "price", precision: 10, scale: 2, default: "0.0", null: false
    t.integer "stock", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "store", default: "demo", null: false
    t.index ["store"], name: "index_products_on_store"
  end

  create_table "sale_items", force: :cascade do |t|
    t.integer "sale_id", null: false
    t.integer "product_id"
    t.integer "barcode_id"
    t.string "name", null: false
    t.string "label"
    t.string "code"
    t.integer "qty", default: 1, null: false
    t.integer "units", default: 1, null: false
    t.decimal "unit_price", precision: 10, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["barcode_id"], name: "index_sale_items_on_barcode_id"
    t.index ["product_id"], name: "index_sale_items_on_product_id"
    t.index ["sale_id"], name: "index_sale_items_on_sale_id"
  end

  create_table "sales", force: :cascade do |t|
    t.integer "admin_user_id"
    t.string "store", default: "alaila", null: false
    t.decimal "total", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "paid", precision: 12, scale: 2
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_user_id"], name: "index_sales_on_admin_user_id"
  end

  add_foreign_key "barcodes", "products"
  add_foreign_key "sale_items", "barcodes", on_delete: :nullify
  add_foreign_key "sale_items", "products"
  add_foreign_key "sale_items", "sales"
  add_foreign_key "sales", "admin_users"
end
