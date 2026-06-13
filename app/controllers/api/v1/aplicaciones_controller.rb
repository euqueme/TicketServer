module Api
  module V1
    class AplicacionesController < Api::ApiController
      # El filtro de autenticación ya viene heredado de ApiController,
      # pero podemos restringir permisos específicos por rol
      before_action :exigir_administrador, only: [:create]
      before_action :set_aplicacion, only: [:show]

      # GET /api/v1/aplicaciones
      def index
        @aplicaciones = Aplicacion.all
        render json: @aplicaciones, status: :ok
      end

      # GET /api/v1/aplicaciones/:id
      def show
        render json: @aplicacion, status: :ok
      end

      # POST /api/v1/aplicaciones
      def create
        @aplicacion = Aplicacion.new(aplicacion_params)

        if @aplicacion.save
          render json: @aplicacion, status: :created
        else
          render json: {
            error: "Error de validación",
            codigo: 422,
            mensaje: "No se pudo registrar la aplicación",
            detalles: @aplicacion.errors.full_messages
          }, status: :unprocessable_entity
        end
      end

      private

      def set_aplicacion
        @aplicacion = Aplicacion.find_by(id: params[:id])
        unless @aplicacion
          render json: { error: "Aplicación no encontrada" }, status: :not_found
        end
      end

      def aplicacion_params
        params.require(:aplicacion).permit(:id, :nombre, :descripcion)
      end

      def exigir_administrador
        unless current_user&.rol == "admin"
          render json: {
            error: "No autorizado",
            codigo: 403,
            mensaje: "Solo los administradores pueden realizar esta acción"
          }, status: :forbidden
        end
      end
    end
  end
end