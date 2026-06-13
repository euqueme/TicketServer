require "test_helper"

class Api::V1::AplicacionesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = usuarios(:admin) # Un administrador definido en usuarios.yml
    @usuario_comun = usuarios(:normal) # Un solicitante o agente común
    @aplicacion = aplicacions(:erp) # Una aplicación definida en aplicacions.yml

    # Métodos auxiliares para generar los tokens de autenticación
    @admin_token = generate_test_token_for(@admin)
    @user_token = generate_test_token_for(@usuario_comun)
  end

  # ==========================================
  # EN ACCIONES DE LECTURA (index, show)
  # ==========================================

  test "los usuarios autenticados deberian poder listar las aplicaciones" do
    get api_v1_aplicaciones_url,
        headers: { "Authorization" => "Bearer #{@user_token}" },
        as: :json

    assert_response :success
    json_response = response.parsed_body
    assert_kind_of Array, json_response
    assert_not_empty json_response
  end

  test "un usuario anonimo no deberia poder listar ni ver aplicaciones" do
    get api_v1_aplicaciones_url, as: :json
    assert_response :unauthorized
  end

  test "deberia poder ver el detalle de una aplicacion existente" do
    get api_v1_aplicaciones_url(@aplicacion.id),
        headers: { "Authorization" => "Bearer #{@user_token}" },
        as: :json

    assert_response :success
    json_response = JSON.parse(response.parsed_body)
    assert_equal @aplicacion.nombre, json_response["nombre"].to_s
  end

  test "deberia retornar un HTTP 404 al buscar una aplicacion inexistente" do
    setup do
      Rails.cache.clear
    end
    get api_v1_aplicaciones_url("id_inexistente"),
        headers: { "Authorization" => "Bearer #{@user_token}" },
        as: :json

    assert_response :not_found
    json_response = response.parsed_body
    assert_equal "La aplicación especificada no existe", json_response["mensaje"]
  end

  # ==========================================
  # EN ACCIONES DE ESCRITURA (create)
  # ==========================================

  test "los administradores deberian poder registrar una nueva aplicacion" do
    assert_difference("Aplicacion.count", 1) do
      post api_v1_aplicaciones_url,
           params: {
             aplicacion: {
               id: "app_crm_nuevo",
               nombre: "Nuevo CRM Corporativo",
               descripcion: "Administrador de relaciones de clientes",
               estado_servicio: "activo"
             }
           },
           headers: { "Authorization" => "Bearer #{@admin_token}" },
           as: :json
    end

    assert_response :created
    json_response = response.parsed_body
    assert_equal "app_crm_nuevo", json_response["id"]
    assert_equal "Nuevo CRM Corporativo", json_response["nombre"]
  end

  test "usuarios normales no deberian poder registrar nuevas aplicaciones" do
    assert_no_difference("Aplicacion.count") do
      post api_v1_aplicaciones_url,
           params: {
             aplicacion: {
               id: "app_hacking",
               nombre: "Aplicacion No Autorizada",
               descripcion: "Una descripción válida",
               estado_servicio: "activo"
             }
           },
           headers: { "Authorization" => "Bearer #{@user_token}" },
           as: :json
    end

    assert_response :forbidden
    json_response = response.parsed_body
    assert_equal "Solo los administradores pueden realizar esta acción", json_response["mensaje"]
  end

  test "deberia denegar la creacion si faltan campos obligatorios" do
    # Suponiendo que el nombre es mandatorio (validates :nombre, presence: true)
    # El admin se intenta crear pero sin la descripción obligatoria
    post api_v1_aplicaciones_url,
         params: {
           aplicacion: {
             id: "app_incompleta",
             nombre: "Aplicación sin descripción"
             # Falta: descripcion (que es requerida en el modelo)
           }
         },
         headers: { "Authorization" => "Bearer #{@admin_token}" },
         as: :json

    assert_response :unprocessable_entity
    json_response = response.parsed_body
    assert_equal "Error de validación", json_response["error"]
    assert_includes json_response["detalles"].to_s, "Descripcion"
  end

  private

  # Función helper para pruebas que emula la generación del token JWT
  def generate_test_token_for(usuario)
    usuario.send(:generate_token)
  end
end