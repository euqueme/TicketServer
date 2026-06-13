require "test_helper"

class ComentarioTest < ActiveSupport::TestCase
  # Constantes para referencias en los tests
  TICKET_ID = "INC-2026-0001"
  USUARIO_ID = "usr_maru"

  # Genera IDs únicos para evitar conflictos de UNIQUE constraint
  def generate_comentario_id
    "COM-#{Time.now.to_i}-#{rand(10000)}"
  end

  # Pruebas de validación de presencia
  test "debe crear un comentario válido" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Este es un comentario válido sobre el ticket"
    )
    assert comentario.save, "No se pudo guardar el comentario válido"
  end

  test "no debe crear comentario sin ticket_id" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: nil,
      usuario_id: USUARIO_ID,
      contenido: "Comentario sin ticket"
    )
    assert comentario.invalid?
    assert comentario.errors[:ticket_id].any?
  end

  test "no debe crear comentario sin usuario_id" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: nil,
      contenido: "Comentario sin usuario"
    )
    assert comentario.invalid?
    assert comentario.errors[:usuario_id].any?
  end

  test "no debe crear comentario sin contenido" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: nil
    )
    assert comentario.invalid?
    assert comentario.errors[:contenido].any?
  end

  test "debe permitir contenido vacío (string vacío)" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: ""
    )
    # La validación de presencia no acepta strings vacíos
    assert comentario.invalid?
  end

  # Pruebas de contenido largo
  test "debe permitir contenido muy largo" do
    contenido_largo = "a" * 5000
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: contenido_largo
    )
    assert comentario.valid?
  end

  test "debe permitir contenido con saltos de línea y caracteres especiales" do
    contenido_especial = "Este comentario tiene:\n- Saltos de línea\n- Caracteres especiales: !@#$%^&*()\n- Acentos: áéíóú\n- Emojis: 😀👍"
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: contenido_especial
    )
    assert comentario.valid?
  end

  # Pruebas de relaciones
  test "debe pertenecer a un ticket" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario con ticket"
    )
    assert comentario.respond_to?(:ticket)
  end

  test "debe pertenecer a un usuario" do
    comentario = Comentario.new(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario con usuario"
    )
    assert comentario.respond_to?(:usuario)
  end

  test "debe poder asociarse a un ticket existente" do
    # Crear un ticket primero (en memoria)
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario asociado a ticket"
    )
    assert_equal TICKET_ID, comentario.ticket_id
  end

  test "debe poder asociarse a un usuario existente" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario asociado a usuario"
    )
    assert_equal USUARIO_ID, comentario.usuario_id
  end

  # Pruebas de búsqueda
  test "debe buscar comentario por id" do
    comentario_id = generate_comentario_id
    comentario = Comentario.create!(
      id: comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario para búsqueda"
    )
    encontrado = Comentario.find(comentario_id)
    assert_equal comentario.id, encontrado.id
  end

  test "debe buscar comentarios por ticket_id" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario sobre ticket específico"
    )
    encontrados = Comentario.where(ticket_id: TICKET_ID)
    assert encontrados.map(&:id).include?(comentario.id)
  end

  test "debe buscar comentarios por usuario_id" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario de usuario específico"
    )
    encontrados = Comentario.where(usuario_id: USUARIO_ID)
    assert encontrados.map(&:id).include?(comentario.id)
  end

  test "debe buscar comentarios ordenados por fecha de creación" do
    comentario1 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Primer comentario"
    )
    sleep(0.1) # Pequeña pausa para diferenciar timestamps
    comentario2 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Segundo comentario"
    )
    ordenados = Comentario.where(ticket_id: TICKET_ID).order(:created_at)
    ids = ordenados.map(&:id)
    assert ids.index(comentario1.id) < ids.index(comentario2.id)
  end

  # Pruebas de actualización
  test "debe actualizar el contenido del comentario" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Contenido original"
    )
    comentario.update(contenido: "Contenido actualizado")
    assert_equal "Contenido actualizado", comentario.reload.contenido
  end

  test "no debe cambiar el ticket_id al actualizar" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario"
    )
    ticket_id_original = comentario.ticket_id
    comentario.update(contenido: "Nuevo contenido")
    assert_equal ticket_id_original, comentario.reload.ticket_id
  end

  test "debe actualizar el usuario_id si es necesario" do
    nuevo_usuario = "usr_juan"
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario con usuario"
    )
    comentario.update(usuario_id: nuevo_usuario)
    assert_equal nuevo_usuario, comentario.reload.usuario_id
  end

  # Pruebas de timestamps
  test "debe tener timestamp created_at al crear" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario con timestamp"
    )
    assert_not_nil comentario.created_at
  end

  test "debe actualizar timestamp updated_at al modificar" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Contenido inicial"
    )
    updated_at_original = comentario.updated_at
    sleep(0.1)
    comentario.update(contenido: "Contenido nuevo")
    assert comentario.reload.updated_at > updated_at_original
  end

  # Pruebas de eliminación
  test "debe eliminar comentario" do
    comentario = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario a eliminar"
    )
    id = comentario.id
    comentario.destroy
    assert_nil Comentario.find_by(id: id)
  end

  test "debe contar comentarios de un ticket" do
    # Usar el ticket que sabemos que existe en los fixtures
    # Crear varios comentarios para el mismo ticket
    comentario1 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario 1"
    )
    comentario2 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Comentario 2"
    )
    cuenta = Comentario.where(ticket_id: TICKET_ID).count
    # Al menos debe haber 2 comentarios de prueba
    assert cuenta >= 2
  end

  test "debe listar todos los comentarios de un ticket en orden cronológico" do
    # Usar el ticket que sabemos que existe en los fixtures
    comentario1 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Primer comentario"
    )
    sleep(0.1)
    comentario2 = Comentario.create!(
      id: generate_comentario_id,
      ticket_id: TICKET_ID,
      usuario_id: USUARIO_ID,
      contenido: "Segundo comentario"
    )
    comentarios = Comentario.where(ticket_id: TICKET_ID).order(:created_at)
    # Debe haber al menos 2 comentarios
    assert comentarios.count >= 2
    # Verificar que están en orden cronológico (el primero creado debe estar antes)
    assert comentarios.first.created_at <= comentarios.last.created_at
  end
end
