class CreateComentarios < ActiveRecord::Migration[8.1]
  def change
    create_table :comentarios, id: :string do |t| # Id estructurado 'COM-0001'
      t.string :ticket_id,  null: false
      t.string :usuario_id, null: false
      t.text :contenido,    null: false

      t.timestamps
    end

    # Claves foráneas cruzadas e integridad referencial en cascada para borrado
    add_foreign_key :comentarios, :tickets, column: :ticket_id, on_delete: :cascade
    add_foreign_key :comentarios, :usuarios, column: :usuario_id

    # Índice de búsqueda secuencial para el hilo del chat del ticket
    add_index :comentarios, [:ticket_id, :created_at]
  end
end
