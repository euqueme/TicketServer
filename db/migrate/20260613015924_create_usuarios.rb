class CreateUsuarios < ActiveRecord::Migration[8.1]
  def change
    create_table :usuarios, id: :string do |t| # string para soportar ids tipo 'usr_maru'
      t.string :nombre_completo, null: false, limit: 150
      t.string :email,           null: false, limit: 150
      t.string :rol,             null: false, default: 'user', limit: 30
      t.string :departamento,    null: false, limit: 100

      t.timestamps # Genera automáticamente creado_en (created_at) y actualizado_en (updated_at)
    end

    # Email único e índice de búsqueda rápida
    add_index :usuarios, :email, unique: true
  end
end
