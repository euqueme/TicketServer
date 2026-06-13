class Ticket < ApplicationRecord
  self.primary_key = :id

  # Definición semántica de Enums de Rails
  enum :tipo, { incidente: 'incidente', solicitud: 'solicitud' }
  enum :prioridad, { baja: 'baja', media: 'media', alta: 'alta', critica: 'critica' }
  enum :estado, { abierto: 'abierto', en_progreso: 'en_progreso', resuelto: 'resuelto', cerrado: 'cerrado' }

  # Relaciones ActiveRecord
  belongs_to :aplicacion, class_name: 'Aplicacion', foreign_key: :aplicacion_id
  belongs_to :creador, class_name: 'Usuario', foreign_key: :creado_por_id
  belongs_to :asignado, class_name: 'Usuario', foreign_key: :asignado_a_id, optional: true
  has_many :comentarios, dependent: :destroy

  before_create :set_uuid_id

  # Validaciones
  validates :titulo, presence: true, length: { maximum: 200 }
  validates :descripcion, presence: true
  
  # Validación de transición de estados de negocio (Requerimiento 3)
  validate :validar_transicion_estado, if: :estado_changed?

  private

  def validar_transicion_estado
    estado_anterior = estado_was

    # Regla: No se puede cerrar si no está resuelto
    if estado == 'cerrado' && estado_anterior != 'resuelto'
      errors.add(:estado, "No se puede cerrar un ticket que no se encuentre en estado 'resuelto' primero.")
    end

    # Regla: No se puede marcar en progreso si no está asignado
    if estado == 'en_progreso' && asignado_a_id.nil?
      errors.add(:estado, "Un ticket no puede pasar a 'En Progreso' sin tener un agente técnico asignado.")
    end
  end

  def set_uuid_id
    self.id = SecureRandom.uuid if self.id.blank?
  end
end
