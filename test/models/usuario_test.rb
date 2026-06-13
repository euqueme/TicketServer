require "test_helper"

class UsuarioTest < ActiveSupport::TestCase
  # Pruebas de validación de presencia
  test "debe crear un usuario válido" do
    usuario = Usuario.new(
      id: "usr_test_001",
      nombre_completo: "Juan Pérez López",
      email: "juan_valido@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.save, "No se pudo guardar el usuario válido"
  end

  test "no debe crear usuario sin nombre completo" do
    usuario = Usuario.new(
      id: "usr_test_002",
      nombre_completo: nil,
      email: "sin_nombre@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
    assert usuario.errors[:nombre_completo].any?
  end

  test "no debe crear usuario sin email" do
    usuario = Usuario.new(
      id: "usr_test_003",
      nombre_completo: "Test User",
      email: nil,
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
    assert usuario.errors[:email].any?
  end

  test "debe asignar rol por defecto si no se proporciona" do
    usuario = Usuario.new(
      id: "usr_test_004",
      nombre_completo: "Test User",
      email: "sin_rol@example.com",
      rol: nil,
      departamento: "Desarrollo"
    )
    # El rol debe tener el valor por defecto "user" antes de validar
    usuario.valid?
    assert_equal "user", usuario.rol
  end

  test "no debe crear usuario sin departamento" do
    usuario = Usuario.new(
      id: "usr_test_005",
      nombre_completo: "Test User",
      email: "sin_depto@example.com",
      rol: "user",
      departamento: nil
    )
    assert usuario.invalid?
    assert usuario.errors[:departamento].any?
  end

  # Pruebas de validación de email
  test "debe validar formato de email válido" do
    usuario = Usuario.new(
      id: "usr_test_006",
      nombre_completo: "Test User",
      email: "email_valido@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.valid?
  end

  test "no debe aceptar email inválido" do
    usuario = Usuario.new(
      id: "usr_test_007",
      nombre_completo: "Test User",
      email: "email_invalido",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
    assert usuario.errors[:email].any?
  end

  # Pruebas de unicidad
  test "el email debe ser único" do
    usuario1 = Usuario.create!(
      id: "usr_test_008",
      nombre_completo: "Primer Usuario",
      email: "email_unico@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    usuario2 = Usuario.new(
      id: "usr_test_009",
      nombre_completo: "Segundo Usuario",
      email: "email_unico@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario2.invalid?
    assert usuario2.errors[:email].any?
  end

  # Pruebas de límites de caracteres
  test "nombre completo no debe exceder 150 caracteres" do
    nombre_largo = "a" * 151
    usuario = Usuario.new(
      id: "usr_test_010",
      nombre_completo: nombre_largo,
      email: "nombre_largo@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
  end

  test "email no debe exceder 150 caracteres" do
    email_largo = "#{"a" * 140}@example.com"
    usuario = Usuario.new(
      id: "usr_test_011",
      nombre_completo: "Test User",
      email: email_largo,
      rol: "user",
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
  end

  test "rol no debe exceder 30 caracteres" do
    rol_largo = "a" * 31
    usuario = Usuario.new(
      id: "usr_test_012",
      nombre_completo: "Test User",
      email: "rol_largo@example.com",
      rol: rol_largo,
      departamento: "Desarrollo"
    )
    assert usuario.invalid?
  end

  test "departamento no debe exceder 100 caracteres" do
    departamento_largo = "a" * 101
    usuario = Usuario.new(
      id: "usr_test_013",
      nombre_completo: "Test User",
      email: "depto_largo@example.com",
      rol: "user",
      departamento: departamento_largo
    )
    assert usuario.invalid?
  end

  # Pruebas de valores por defecto
  test "rol debe tener valor por defecto 'user'" do
    usuario = Usuario.create!(
      id: "usr_test_014",
      nombre_completo: "Test User",
      email: "rol_defecto@example.com",
      rol: nil,
      departamento: "Desarrollo"
    )
    assert_equal "user", usuario.rol
  end

  # Pruebas de búsqueda
  test "debe buscar usuario por email" do
    usuario = Usuario.create!(
      id: "usr_test_015",
      nombre_completo: "Test User",
      email: "buscar_por_email@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    encontrado = Usuario.find_by(email: "buscar_por_email@example.com")
    assert_equal usuario.id, encontrado.id
  end

  test "debe buscar usuario por id" do
    usuario = Usuario.create!(
      id: "usr_test_016",
      nombre_completo: "Test User",
      email: "buscar_por_id@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    encontrado = Usuario.find("usr_test_016")
    assert_equal usuario.email, encontrado.email
  end

  # Pruebas de actualización
  test "debe actualizar usuario exitosamente" do
    usuario = Usuario.create!(
      id: "usr_test_017",
      nombre_completo: "Nombre Original",
      email: "actualizar@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    usuario.update(nombre_completo: "Carlos López Martínez")
    assert_equal "Carlos López Martínez", usuario.reload.nombre_completo
  end

  # Pruebas de eliminación
  test "debe eliminar usuario" do
    usuario = Usuario.create!(
      id: "usr_test_018",
      nombre_completo: "Test User",
      email: "eliminar@example.com",
      rol: "user",
      departamento: "Desarrollo"
    )
    id = usuario.id
    usuario.destroy
    assert_nil Usuario.find_by(id: id)
  end
end
