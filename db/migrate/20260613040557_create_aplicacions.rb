class CreateAplicacions < ActiveRecord::Migration[8.1]
  def change
    create_table :aplicacions, id: :string do |t| # Id estructurado 'app_erp'
      t.string :nombre,          null: false, limit: 100
      t.string :descripcion,     null: false, limit: 255
      t.string :estado_servicio, null: false, default: 'activo', limit: 30

      t.timestamps
    end
  end
end
