class CreateTickets < ActiveRecord::Migration[8.1]
 def change
    create_table :tickets, id: :string do |t| # Id estructurado 'INC-2026-0001'
      t.string :titulo,      null: false, limit: 200
      t.text :descripcion,   null: false
      t.string :tipo,        null: false, limit: 30
      t.string :prioridad,   null: false, limit: 20
      t.string :estado,      null: false, default: 'abierto', limit: 30
      
      # Foránea a aplicaciones
      t.string :aplicacion_id, null: false
      
      # Foráneas compuestas de relaciones con Usuarios
      t.string :creado_por_id, null: false
      t.string :asignado_a_id, null: true

      t.timestamps
    end

    # Claves foráneas manuales de Rails apuntando a la tabla 'usuarios'
    add_foreign_key :tickets, :usuarios, column: :creado_por_id
    add_foreign_key :tickets, :usuarios, column: :asignado_a_id, on_delete: :nullify
    add_foreign_key :tickets, :aplicacions, column: :aplicacion_id

    # Índices optimizados para listado, ordenamiento y dashboard
    add_index :tickets, :estado
    add_index :tickets, :prioridad
    add_index :tickets, [:aplicacion_id, :estado], name: 'index_tickets_on_app_and_status'
  end
end
