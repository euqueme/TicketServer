class Comentario < ApplicationRecord
  # Relaciones
  belongs_to :ticket
  belongs_to :usuario

  # Validaciones
  validates :ticket_id, presence: true
  validates :usuario_id, presence: true
  validates :contenido, presence: true
end
