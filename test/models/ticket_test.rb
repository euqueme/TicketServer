require "test_helper"

class TicketTest < ActiveSupport::TestCase
  # Estos IDs deben coincidir con los usuarios y aplicaciones en los fixtures
  USUARIO_CREADOR = "usr_maru"
  USUARIO_ASIGNADO = "usr_juan"
  APLICACION = "app_erp"

  # Genera IDs únicos para evitar conflictos de UNIQUE constraint
  def generate_ticket_id
    "INC-#{Time.now.to_i}-#{rand(10000)}"
  end

  # Pruebas de validación de presencia
  test "debe crear un ticket válido" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Error de conexión",
      descripcion: "No se puede acceder al sistema",
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.save, "No se pudo guardar el ticket válido"
  end

  test "no debe crear ticket sin titulo" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: nil,
      descripcion: "No se puede acceder al sistema",
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.invalid?
    assert ticket.errors[:titulo].any?
  end

  test "no debe crear ticket sin descripción" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Error de conexión",
      descripcion: nil,
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.invalid?
    assert ticket.errors[:descripcion].any?
  end

  # Pruebas de límites de caracteres
  test "titulo no debe exceder 200 caracteres" do
    titulo_largo = "a" * 201
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: titulo_largo,
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.invalid?
    assert ticket.errors[:titulo].any?
  end

  test "titulo debe permitir hasta 200 caracteres" do
    titulo_valido = "a" * 200
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: titulo_valido,
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.valid?
  end

  # Pruebas de enums
  test "debe aceptar tipo 'incidente'" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Error de conexión",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "alta",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.valid?
    assert_equal "incidente", ticket.tipo
  end

  test "debe aceptar tipo 'solicitud'" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Solicitud de nuevo usuario",
      descripcion: "Una descripción válida",
      tipo: "solicitud",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.valid?
    assert_equal "solicitud", ticket.tipo
  end

  test "debe aceptar todas las prioridades válidas" do
    ["baja", "media", "alta", "critica"].each do |prioridad|
      ticket = Ticket.new(
        id: generate_ticket_id,
        titulo: "Ticket con prioridad #{prioridad}",
        descripcion: "Una descripción válida",
        tipo: "incidente",
        prioridad: prioridad,
        estado: "abierto",
        aplicacion_id: APLICACION,
        creado_por_id: USUARIO_CREADOR
      )
      assert ticket.valid?, "No aceptó prioridad #{prioridad}"
    end
  end

  test "estado por defecto debe ser 'abierto'" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket con estado por defecto",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert_equal "abierto", ticket.estado
  end

  # Pruebas de transición de estados
  test "no debe cambiar a 'cerrado' si no está en 'resuelto'" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket en estado abierto",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    ticket.estado = "cerrado"
    assert ticket.invalid?
    assert ticket.errors[:estado].any?
  end

  test "debe cambiar a 'cerrado' si está en 'resuelto'" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket resuelto",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "resuelto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    ticket.estado = "cerrado"
    assert ticket.valid?
  end

  test "no debe cambiar a 'en_progreso' sin agente asignado" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket sin agente",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    ticket.estado = "en_progreso"
    assert ticket.invalid?
    assert ticket.errors[:estado].any?
  end

  test "debe cambiar a 'en_progreso' si tiene agente asignado" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket con agente",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR,
      asignado_a_id: USUARIO_ASIGNADO
    )
    ticket.estado = "en_progreso"
    assert ticket.valid?
  end

  # Pruebas de relaciones
  test "debe pertenecer a una aplicación" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Ticket con aplicación",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.respond_to?(:aplicacion)
  end

  test "debe pertenecer a un usuario creador" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Ticket con creador",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    assert ticket.respond_to?(:creador)
  end

  test "puede tener un usuario asignado (opcional)" do
    ticket = Ticket.new(
      id: generate_ticket_id,
      titulo: "Ticket sin asignado",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR,
      asignado_a_id: nil
    )
    assert ticket.valid?
    assert ticket.respond_to?(:asignado)
  end

  # Pruebas de búsqueda
  test "debe buscar ticket por id" do
    ticket_id = generate_ticket_id
    ticket = Ticket.create!(
      id: ticket_id,
      titulo: "Ticket para búsqueda",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    encontrado = Ticket.find(ticket_id)
    assert_equal ticket.id, encontrado.id
  end

  test "debe buscar ticket por estado" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket en progreso",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "en_progreso",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR,
      asignado_a_id: USUARIO_ASIGNADO
    )
    encontrados = Ticket.where(estado: "en_progreso")
    assert encontrados.map(&:id).include?(ticket.id)
  end

  test "debe buscar tickets por prioridad" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket crítico",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "critica",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    encontrados = Ticket.where(prioridad: "critica")
    assert encontrados.map(&:id).include?(ticket.id)
  end

  test "debe buscar tickets por aplicación" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket de aplicación ERP",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    encontrados = Ticket.where(aplicacion_id: APLICACION)
    assert encontrados.map(&:id).include?(ticket.id)
  end

  # Pruebas de actualización
  test "debe actualizar titulo del ticket" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Título original",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    ticket.update(titulo: "Título actualizado")
    assert_equal "Título actualizado", ticket.reload.titulo
  end

  test "debe actualizar estado del ticket correctamente" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket que será resuelto",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    ticket.update(estado: "resuelto")
    assert_equal "resuelto", ticket.reload.estado
  end

  test "debe actualizar agente asignado" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket a asignar",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR,
      asignado_a_id: nil
    )
    ticket.update(asignado_a_id: USUARIO_ASIGNADO)
    assert_equal USUARIO_ASIGNADO, ticket.reload.asignado_a_id
  end

  # Pruebas de eliminación
  test "debe eliminar ticket" do
    ticket = Ticket.create!(
      id: generate_ticket_id,
      titulo: "Ticket a eliminar",
      descripcion: "Una descripción válida",
      tipo: "incidente",
      prioridad: "media",
      estado: "abierto",
      aplicacion_id: APLICACION,
      creado_por_id: USUARIO_CREADOR
    )
    id = ticket.id
    ticket.destroy
    assert_nil Ticket.find_by(id: id)
  end
end
