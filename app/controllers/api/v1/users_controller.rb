# app/controllers/api/v1/users_controller.rb
module Api
  module V1
    class UsersController < Api::ApiController
      # Define tus acciones de administrador...
      before_action :require_admin, only: [:index, :create, :show]

      def index
        @users = Usuario.all
        render json: @users, status: :ok
      end

      def show
        @user = Usuario.find(params[:id])
        render json: @user, status: :ok
      end

      def create
        @user = Usuario.new(user_params)
        if @user.save
          render json: @user, status: :created
        else
          render json: { error: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:usuario).permit(:id, :nombre_completo, :email, :rol, :departamento) # Ajusta tus atributos
      end

      def require_admin
        unless @current_user&.rol == 'admin' # O el método que uses para validar admin
          render json: { error: 'No autorizado: Se requieren privilegios de administrador' }, status: :forbidden
        end
      end
    end
  end
end