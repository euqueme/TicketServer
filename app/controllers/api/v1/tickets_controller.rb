module Api::V1
  class TicketsController < ApiController
    before_action :set_ticket, only: [:show, :update, :destroy]
    before_action :autorizar_propietario_o_administrador!, only: [:show, :update, :destroy]

    # GET /api/v1/tickets
    def index
      if @current_user.rol == 'admin'
        @tickets = Ticket.all
      else
        @tickets = Ticket.where(usuario_id: @current_user.id)
      end
      render json: @tickets, status: :ok
    end

    # GET /api/v1/tickets/:id
    def show
      render json: @ticket, status: :ok
    end

    # POST /api/v1/tickets
    def create
      @ticket = Ticket.new(ticket_params)
      
      # Si no es administrador, forzar que el ticket pertenezca al usuario autenticado
      @ticket.usuario_id = @current_user.id unless @current_user.rol == 'admin'

      if @ticket.save
        render json: @ticket, status: :created
      else
        render json: { errors: @ticket.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # PATCH/PUT /api/v1/tickets/:id
    def update
      if @ticket.update(ticket_params)
        render json: @ticket, status: :ok
      else
        render json: { errors: @ticket.errors.full_messages }, status: :unprocessable_entity
      end
    end

    # DELETE /api/v1/tickets/:id
    def destroy
      @ticket.destroy
      head :no_content
    end

    private

    def set_ticket
      @ticket = Ticket.find(params[:id])
    rescue ActiveRecord::RecordNotFound
      render json: { error: 'Ticket no encontrado' }, status: :not_found
    end

    def autorizar_propietario_o_administrador!
      unless @current_user.rol == 'admin' || @ticket.usuario_id == @current_user.id
        render json: { error: 'No autorizado para acceder a este recurso' }, status: :forbidden
      end
    end

    def ticket_params
      # Permitimos usuario_id solo si es administrador para poder asignar tickets
      if @current_user.rol == 'admin'
        params.require(:ticket).permit(:titulo, :descripcion, :estado, :prioridad, :usuario_id, :aplicacion_id)
      else
        params.require(:ticket).permit(:titulo, :descripcion, :estado, :prioridad, :aplicacion_id)
      end
    end
  end
end