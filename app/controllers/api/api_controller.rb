# app/controllers/api/api_controller.rb
module Api
  class ApiController < ActionController::API
    before_action :authenticate_request
    attr_reader :current_user
    # Manejo global para registros no encontrados
    rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

    private

    def record_not_found(error)
      render json: { error: "Registro no encontrado" }, status: :not_found
    end

    def authenticate_request
      header = request.headers['Authorization']
      token = header.split(' ').last if header.present?

      if token
        begin
          verifier = ActiveSupport::MessageVerifier.new(Rails.application.secret_key_base)
          # Desciframos el ID criptográficamente
          user_id = verifier.verify(token)
          @current_user = Usuario.find_by(id: user_id)
        rescue ActiveSupport::MessageVerifier::InvalidSignature
          render json: { error: 'No autorizado', mensaje: 'Token inválido o expirado' }, status: :unauthorized
          return
        end
      end

      unless @current_user
        render json: { error: 'No autorizado', mensaje: 'Se requiere token de autenticación' }, status: :unauthorized
      end
    end
  end
end