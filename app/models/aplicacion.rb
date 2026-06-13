class Aplicacion < ApplicationRecord
  # Validaciones de presencia
  validates :nombre, presence: true, length: { maximum: 100 }
  validates :descripcion, presence: true, length: { maximum: 255 }
  validates :estado_servicio, presence: true, length: { maximum: 30 }

  # Valor por defecto para estado_servicio
  before_validation :set_default_estado_servicio

  private

  def set_default_estado_servicio
    self.estado_servicio ||= "activo"
  end
end
