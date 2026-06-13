class Usuario < ApplicationRecord
  # Validaciones de presencia
  validates :nombre_completo, presence: true, length: { maximum: 150 }
  validates :email, presence: true, length: { maximum: 150 }, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP, message: "debe ser un email válido" }
  validates :rol, presence: true, length: { maximum: 30 }
  validates :departamento, presence: true, length: { maximum: 100 }

  # Valor por defecto para rol
  before_validation :set_default_rol

  private

  def set_default_rol
    self.rol ||= "user"
  end

  def generate_token
    verifier = ActiveSupport::MessageVerifier.new(Rails.application.secret_key_base)
    verifier.generate(self.id)
  end
end
