require "test_helper"

class Api::V1::TicketsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = usuarios(:admin)   # Asume admin en usuarios.yml
    @user = usuarios(:normal)   # Asume usuario estándar en usuarios.yml
    @app = aplicaciones(:erp) # Asume aplicación existente en aplicaciones.yml
    @ticket = tickets(:ticket_uno)

    # Generamos los encabezados de autorización correspondientes
    @admin_headers = { 'Authorization' => "Bearer #{generar_token_test(@admin)}" }
    @user_headers = { 'Authorization' => "Bearer #{generar_token_test(@user)}" }
  end

  # --- PRUEBAS DE ACCESO / LECTURA (INDEX / SHOW) ---

  test "los administradores deberian poder listar todos los tickets" do
    get api_v1_tickets_url, headers: @admin_headers, as: :json
    assert_response :success
    json_response = JSON.parse(response.body)
    assert_kind_of Array, json_response
  end

  test "los usuarios normales solo deberian poder ver sus propios tickets" do
    get api_v1_tickets_url, headers: @user_headers, as: :json
    assert_response :success
    json_response = JSON.parse(response.body)
    
    # Verifica que solo contenga sus tickets asociados
    json_response.each do |ticket|
      assert_equal @user.id, ticket["usuario_id"]
    end
  end

  test "un usuario deberia poder ver los detalles de su propio ticket" do
    get api_v1_ticket_url(@ticket), headers: @user_headers, as: :json
    assert_response :success
  end

  test "un usuario no deberia poder acceder al ticket de otro usuario" do
    ticket_ajeno = tickets(:ticket_dos) # Pertenece a usuario_dos
    get api_v1_ticket_url(ticket_ajeno), headers: @user_headers, as: :json
    assert_response :forbidden
  end

  # --- PRUEBAS DE CREACIÓN (CREATE) ---

  test "un usuario deberia poder levantar un ticket asignado a si mismo" do
    assert_difference("Ticket.count", 1) do
      post api_v1_tickets_url,
        params: { 
          ticket: { 
            titulo: "Nuevo Bug Encontrado", 
            descripcion: "La pantalla se queda colgada", 
            estado: "abierto", 
            prioridad: "alta",
            aplicacion_id: @app.id 
          } 
        },
        headers: @user_headers,
        as: :json
    end
    assert_response :created
    json_response = JSON.parse(response.body)
    assert_equal @user.id, json_response["usuario_id"]
  end

  # --- PRUEBAS DE EDICIÓN Y BORRADO (UPDATE / DESTROY) ---

  test "un usuario deberia poder actualizar su propio ticket" do
    patch api_v1_ticket_url(@ticket),
      params: { ticket: { estado: "resuelto" } },
      headers: @user_headers,
      as: :json
    assert_response :success
    @ticket.reload
    assert_equal "resuelto", @ticket.estado
  end

  test "un administrador deberia poder eliminar cualquier ticket" do
    assert_difference("Ticket.count", -1) do
      delete api_v1_ticket_url(@ticket), headers: @admin_headers, as: :json
    end
    assert_response :no_content
  end

  private

  # Helper para simular de forma segura la codificación del token en pruebas
  def generar_token_test(usuario)
    usuario.send(:generate_token) rescue "token_mock_#{usuario.id}"
  end
end