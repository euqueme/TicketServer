require "test_helper"

class AplicacionTest < ActiveSupport::TestCase
  # Pruebas de validación de presencia
  test "debe crear una aplicación válida" do
    aplicacion = Aplicacion.new(
      id: "app_test_001",
      nombre: "Sistema de Tickets",
      descripcion: "Sistema para gestionar tickets de soporte técnico",
      estado_servicio: "activo"
    )
    assert aplicacion.save, "No se pudo guardar la aplicación válida"
  end

  test "no debe crear aplicación sin nombre" do
    aplicacion = Aplicacion.new(
      id: "app_test_002",
      nombre: nil,
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    assert aplicacion.invalid?
    assert aplicacion.errors[:nombre].any?
  end

  test "no debe crear aplicación sin descripción" do
    aplicacion = Aplicacion.new(
      id: "app_test_003",
      nombre: "Aplicación Test",
      descripcion: nil,
      estado_servicio: "activo"
    )
    assert aplicacion.invalid?
    assert aplicacion.errors[:descripcion].any?
  end

  test "no debe crear aplicación sin estado_servicio" do
    aplicacion = Aplicacion.new(
      id: "app_test_004",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: nil
    )
    # El estado_servicio debe tener el valor por defecto "activo"
    aplicacion.valid?
    assert_equal "activo", aplicacion.estado_servicio
  end

  # Pruebas de límites de caracteres
  test "nombre no debe exceder 100 caracteres" do
    nombre_largo = "a" * 101
    aplicacion = Aplicacion.new(
      id: "app_test_005",
      nombre: nombre_largo,
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    assert aplicacion.invalid?
  end

  test "descripcion no debe exceder 255 caracteres" do
    descripcion_larga = "a" * 256
    aplicacion = Aplicacion.new(
      id: "app_test_006",
      nombre: "Aplicación Test",
      descripcion: descripcion_larga,
      estado_servicio: "activo"
    )
    assert aplicacion.invalid?
  end

  test "estado_servicio no debe exceder 30 caracteres" do
    estado_largo = "a" * 31
    aplicacion = Aplicacion.new(
      id: "app_test_007",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: estado_largo
    )
    assert aplicacion.invalid?
  end

  # Pruebas de valores por defecto
  test "estado_servicio debe tener valor por defecto 'activo'" do
    aplicacion = Aplicacion.create!(
      id: "app_test_008",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: nil
    )
    assert_equal "activo", aplicacion.estado_servicio
  end

  # Pruebas de búsqueda
  test "debe buscar aplicación por nombre" do
    aplicacion = Aplicacion.create!(
      id: "app_test_009",
      nombre: "Aplicación Búsqueda",
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    encontrada = Aplicacion.find_by(nombre: "Aplicación Búsqueda")
    assert_equal aplicacion.id, encontrada.id
  end

  test "debe buscar aplicación por id" do
    aplicacion = Aplicacion.create!(
      id: "app_test_010",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    encontrada = Aplicacion.find("app_test_010")
    assert_equal aplicacion.nombre, encontrada.nombre
  end

  # Pruebas de actualización
  test "debe actualizar aplicación exitosamente" do
    aplicacion = Aplicacion.create!(
      id: "app_test_011",
      nombre: "Nombre Original",
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    aplicacion.update(nombre: "Nombre Actualizado")
    assert_equal "Nombre Actualizado", aplicacion.reload.nombre
  end

  test "debe actualizar estado_servicio" do
    aplicacion = Aplicacion.create!(
      id: "app_test_012",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    aplicacion.update(estado_servicio: "inactivo")
    assert_equal "inactivo", aplicacion.reload.estado_servicio
  end

  # Pruebas de eliminación
  test "debe eliminar aplicación" do
    aplicacion = Aplicacion.create!(
      id: "app_test_013",
      nombre: "Aplicación Test",
      descripcion: "Una descripción válida",
      estado_servicio: "activo"
    )
    id = aplicacion.id
    aplicacion.destroy
    assert_nil Aplicacion.find_by(id: id)
  end
end
