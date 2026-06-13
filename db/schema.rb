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

ActiveRecord::Schema[8.1].define(version: 2026_06_13_052722) do
  create_table "aplicacions", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "descripcion", limit: 255, null: false
    t.string "estado_servicio", limit: 30, default: "activo", null: false
    t.string "nombre", limit: 100, null: false
    t.datetime "updated_at", null: false
  end

  create_table "comentarios", id: :string, force: :cascade do |t|
    t.text "contenido", null: false
    t.datetime "created_at", null: false
    t.string "ticket_id", null: false
    t.datetime "updated_at", null: false
    t.string "usuario_id", null: false
    t.index ["ticket_id", "created_at"], name: "index_comentarios_on_ticket_id_and_created_at"
  end

  create_table "tickets", id: :string, force: :cascade do |t|
    t.string "aplicacion_id", null: false
    t.string "asignado_a_id"
    t.string "creado_por_id", null: false
    t.datetime "created_at", null: false
    t.text "descripcion", null: false
    t.string "estado", limit: 30, default: "abierto", null: false
    t.string "prioridad", limit: 20, null: false
    t.string "tipo", limit: 30, null: false
    t.string "titulo", limit: 200, null: false
    t.datetime "updated_at", null: false
    t.index ["aplicacion_id", "estado"], name: "index_tickets_on_app_and_status"
    t.index ["estado"], name: "index_tickets_on_estado"
    t.index ["prioridad"], name: "index_tickets_on_prioridad"
  end

  create_table "usuarios", id: :string, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "departamento", limit: 100, null: false
    t.string "email", limit: 150, null: false
    t.string "nombre_completo", limit: 150, null: false
    t.string "rol", limit: 30, default: "user", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_usuarios_on_email", unique: true
  end

  add_foreign_key "comentarios", "tickets", on_delete: :cascade
  add_foreign_key "comentarios", "usuarios"
  add_foreign_key "tickets", "aplicacions"
  add_foreign_key "tickets", "usuarios", column: "asignado_a_id", on_delete: :nullify
  add_foreign_key "tickets", "usuarios", column: "creado_por_id"
end
