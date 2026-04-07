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

ActiveRecord::Schema[8.1].define(version: 2026_04_07_053820) do
  create_table "cards", force: :cascade do |t|
    t.string "answer", null: false
    t.datetime "created_at", null: false
    t.float "difficulty", default: 0.0, null: false
    t.datetime "due"
    t.string "external_id"
    t.integer "lapses", default: 0, null: false
    t.datetime "last_review"
    t.string "question", null: false
    t.integer "reference_id"
    t.integer "reps", default: 0, null: false
    t.float "stability", default: 0.0, null: false
    t.integer "state", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_cards_on_external_id", unique: true
    t.index ["reference_id"], name: "index_cards_on_reference_id"
  end

  create_table "references", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "identifier", null: false
    t.string "source", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["source", "identifier"], name: "index_references_on_source_and_identifier", unique: true
  end

  add_foreign_key "cards", "references"
end
