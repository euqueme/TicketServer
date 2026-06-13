# db/seeds.rb

puts "=== Iniciando limpieza de la base de datos ==="
# Es crucial borrar en este orden debido a las restricciones de llaves foráneas (Foreign Keys)
Comentario.destroy_all
puts "✓ Comentarios eliminados."
Ticket.destroy_all
puts "✓ Tickets eliminados."
Usuario.destroy_all
puts "✓ Usuarios eliminados."
Aplicacion.destroy_all
puts "✓ Aplicaciones eliminadas."

puts "\n=== Creando Aplicaciones ==="
app_erp = Aplicacion.create!(
  id: "app_erp",
  nombre: "Sistema ERP",
  descripcion: "Sistema de planificación de recursos empresariales para finanzas, compras e inventario.",
  estado_servicio: "activo"
)

app_crm = Aplicacion.create!(
  id: "app_crm",
  nombre: "Sistema CRM",
  descripcion: "Sistema para la gestión de relaciones con clientes y seguimiento de leads.",
  estado_servicio: "activo"
)

app_portal = Aplicacion.create!(
  id: "app_portal",
  nombre: "Portal del Empleado",
  descripcion: "Plataforma de autoservicio para consulta de nómina, vacaciones y trámites internos.",
  estado_servicio: "activo"
)
puts "✓ #{Aplicacion.count} Aplicaciones creadas correctamente."


puts "\n=== Creando Usuarios ==="
# Administradores
admin_maru = Usuario.create!(
  id: "usr_maru",
  nombre_completo: "María Rodríguez",
  email: "maru@example.com",
  rol: "admin",
  departamento: "Desarrollo de Software"
)

admin_test = Usuario.create!(
  id: "usr_fixture_003",
  nombre_completo: "Administrador de Pruebas",
  email: "admin@example.com",
  rol: "admin",
  departamento: "Soporte de TI"
)

# Agentes de Soporte (Usuarios con rol de soporte técnico, listos para asignación)
agente_juan = Usuario.create!(
  id: "usr_juan",
  nombre_completo: "Juan García",
  email: "juan@example.com",
  rol: "user",
  departamento: "Soporte Técnico"
)

agente_diego = Usuario.create!(
  id: "usr_fixture_001",
  nombre_completo: "Diego Pérez",
  email: "fixture_uno@example.com",
  rol: "user",
  departamento: "Soporte Corporativo"
)

# Usuarios Solicitantes / Normales
req_normal = Usuario.create!(
  id: "usr_fixture_004",
  nombre_completo: "Usuario Normal",
  email: "user@example.com",
  rol: "solicitante",
  departamento: "Ventas y Mercadeo"
)

req_sofia = Usuario.create!(
  id: "usr_fixture_002",
  nombre_completo: "Sofía Castro",
  email: "fixture_dos@example.com",
  rol: "solicitante",
  departamento: "Recursos Humanos"
)
puts "✓ #{Usuario.count} Usuarios creados correctamente."


puts "\n=== Creando Tickets ==="
# TICKET 1: Abierto (Sin asignar, creado por Sofía)
ticket_abierto = Ticket.create!(
  id: "INC-2026-0001",
  titulo: "Fallo en flujo de aprobación de vacaciones",
  descripcion: "El portal no me permite enviar el formulario de solicitud, genera un error 500 al dar click en 'Enviar'.",
  tipo: "solicitud",
  prioridad: "media",
  estado: "abierto",
  aplicacion: app_portal,
  creador: req_sofia,
  asignado: nil # Abierto y sin asignar
)

# TICKET 2: En Progreso (Cumple la regla: tiene agente asignado)
ticket_progreso = Ticket.create!(
  id: "INC-2026-0002",
  titulo: "Error de conexión en módulo de reportes ERP",
  descripcion: "Módulo de compras no responde al intentar exportar el reporte mensual de inventarios.",
  tipo: "incidente",
  prioridad: "alta",
  estado: "en_progreso",
  aplicacion: app_erp,
  creador: req_normal,
  asignado: agente_juan # Requisito del modelo para estar 'en_progreso'
)

# TICKET 3: Resuelto (Listo para ser cerrado después si fuera necesario)
ticket_resuelto = Ticket.create!(
  id: "INC-2026-0003",
  titulo: "Error al actualizar datos en CRM",
  descripcion: "No puedo modificar el número telefónico de las cuentas de clientes corporativos.",
  tipo: "incidente",
  prioridad: "baja",
  estado: "resuelto",
  aplicacion: app_crm,
  creador: req_normal,
  asignado: agente_diego
)

# TICKET 4: Cerrado (Debe haberse resuelto antes. Para el seed lo creamos directamente omitiendo validaciones de transición histórica si es necesario, o creándolo en estado resuelto primero y luego actualizándolo)
ticket_cerrado = Ticket.new(
  id: "INC-2026-0004",
  titulo: "Restablecimiento de contraseña de accesos",
  descripcion: "Solicito apoyo restableciendo mi contraseña de Active Directory.",
  tipo: "solicitud",
  prioridad: "baja",
  estado: "resuelto", # Lo creamos como resuelto primero para saltar la validación histórica
  aplicacion: app_erp,
  creador: req_sofia,
  asignado: agente_juan
)
ticket_cerrado.save!
ticket_cerrado.update!(estado: "cerrado") # Ahora pasa a cerrado de forma válida
puts "✓ #{Ticket.count} Tickets creados correctamente."


puts "\n=== Creando Comentarios ==="
# Comentarios en el Ticket en Progreso
Comentario.create!(
  id: "COM-#{SecureRandom.hex(4)}",
  contenido: "He revisado los logs del servidor ERP y parece ser un bloqueo temporal en la base de datos de pruebas. Procedo a reiniciar el pool de conexiones.",
  ticket: ticket_progreso,
  usuario: agente_juan
)

Comentario.create!(
  id: "COM-#{SecureRandom.hex(4)}",
  contenido: "Muchas gracias Juan, quedo atenta a la confirmación para validar desde mi terminal.",
  ticket: ticket_progreso,
  usuario: req_normal
)

# Comentario en el Ticket Resuelto
Comentario.create!(
  id: "COM-#{SecureRandom.hex(4)}",
  contenido: "El problema residía en los permisos de escritura del rol. Se ha corregido a nivel base de datos y ahora los cambios se guardan correctamente.",
  ticket: ticket_resuelto,
  usuario: agente_diego
)
puts "✓ #{Comentario.count} Comentarios agregados correctamente."

puts "\n=== Base de datos poblada exitosamente ==="