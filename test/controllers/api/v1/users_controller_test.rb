# test/controllers/api/v1/users_controller_test.rb
require "test_helper"

class Api::V1::UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = usuarios(:admin)
    @normal = usuarios(:normal)

    # Generamos los tokens encriptados en tiempo de ejecución
    @admin_token = @admin.send(:generate_token)
    @normal_token = @normal.send(:generate_token)
  end

  test "los administradores deberian poder crear un usuario valido" do
    assert_difference("Usuario.count", 1) do
      post api_v1_users_url,
           headers: { "Authorization" => "Bearer #{@admin_token}" },
           params: { usuario: {id: "usr_nuevo", nombre_completo: "Nuevo Usuario", email: "nuevo@example.com", rol: "solicitante", departamento: "Ventas y Mercadeo" } },
           as: :json
    end
    assert_response :created
  end

  test "usuarios regulares no deberian poder crear un usuario valido" do
    assert_no_difference("Usuario.count") do
      post api_v1_users_url,
           headers: { "Authorization" => "Bearer #{@normal_token}" },
           params: { usuario: {id: "usr_nuevo", nombre_completo: "Nuevo Usuario", email: "nuevo@example.com", rol: "solicitante", departamento: "Ventas y Mercadeo" } },
           as: :json
    end
    assert_response :forbidden
  end

  test "un administrador deberia poder ver los detalles de cualquier usuario" do
    get api_v1_user_url(@normal),
        headers: { "Authorization" => "Bearer #{@admin_token}" },
        as: :json
    assert_response :success
  end
end