# API de Gestión de Incidentes y Solicitudes 🎫

Esta es una API REST robusta construida con **Ruby on Rails 8** diseñada para la gestión, seguimiento y resolución de incidentes técnicos y solicitudes de aplicaciones internas.

---

## 🚀 Requisitos Previos

Asegúrate de tener instalado en tu entorno de desarrollo local:
* **Ruby (v3.2 o superior)** (Recomendado v3.3.0+)
* **Rails (v8.1 o superior)**
* **Base de datos**: SQLite (por defecto en desarrollo) o PostgreSQL según tu archivo `config/database.yml`.

---

## 🛠️ Instalación y Configuración de la BD

Sigue estos pasos detallados para poner en marcha la aplicación:

### 1. Instalar dependencias
Usa Bundler para instalar todas las gemas requeridas del proyecto:
```bash
bundle install
```

### 2. Configurar y Poblar la Base de Datos
Ejecuta la suite de tareas de Rails para crear la base de datos, aplicar las migraciones correspondientes y poblar las tablas con datos reales iniciales para realizar pruebas:

```bash
# Crea la base de datos de desarrollo y pruebas
bin/rails db:create

# Ejecuta las migraciones de base de datos
bin/rails db:migrate

# Puebla la base de datos con los registros de prueba (seeds)
bin/rails db:seed
```

O puedes realizar todo en un solo comando rápido con:
```bash
bin/rails db:prepare
```

### 3. Iniciar el Servidor de Desarrollo
Una vez configurada la base de datos, arranca tu servidor Puma local:
```bash
bin/rails server
```
Por defecto, la API estará disponible en `http://localhost:3000`.

---

## 📊 Poblamiento de Datos (`db/seeds.rb`)

La aplicación incluye un completo archivo de precompilación (`db/seeds.rb`) que vacía las tablas e introduce datos consistentes con las reglas de negocio y restricciones de llaves foráneas definidas. Crea:
* **6 Usuarios** con roles diferenciados (`admin`, `user`) y departamentos.
* **3 Aplicaciones Internas** (`Sistema ERP`, `Sistema CRM`, `Portal de RRHH`).
* **4 Tickets** en distintos estados (`abierto`, `en_progreso`, `resuelto`, `cerrado`) respetando rigurosamente las transiciones del modelo.
* **Comentarios** simulando un flujo de soporte técnico real.

---

## 📑 Estructura de Solicitudes (REST API - Tickets)

La gestión de tickets cuenta con restricciones lógicas de negocio, validaciones estrictas de tipos o enums de Rails, y requiere mapeos de llaves foráneas válidas.

Los valores válidos para los Enums son:
* **`tipo`**: `incidente` o `solicitud`
* **`prioridad`**: `baja`, `media`, `alta`, `critica`
* **`estado`**: `abierto`, `en_progreso`, `resuelto`, `cerrado`

### 1. Crear un Ticket (`POST /api/v1/tickets`)
Crea un nuevo ticket en el sistema.

* **Cabecera obligatoria**: `Content-Type: application/json`
* **Cuerpo de la Solicitud (JSON)**:
```json
{
  "ticket": {
    "titulo": "Fallo en la sincronización de facturas ERP",
    "descripcion": "El proceso síncrono diario falló arrojando código 500 al conectar con el servidor externo.",
    "tipo": "incidente",
    "prioridad": "alta",
    "aplicacion_id": "app_erp",
    "creado_por_id": "usr_maru"
  }
}
```
* **Respuesta Exitosa (`201 Created`)**:
```json
{
  "id": "e2920c5d-2fc5-4200-b68a-ef8ad4dcb01f",
  "titulo": "Fallo en la sincronización de facturas ERP",
  "descripcion": "El proceso síncrono diario falló arrojando código 500 al conectar con el servidor externo.",
  "tipo": "incidente",
  "prioridad": "alta",
  "estado": "abierto",
  "aplicacion_id": "app_erp",
  "creado_por_id": "usr_maru",
  "asignado_a_id": null,
  "created_at": "2026-06-13T13:40:00.000Z",
  "updated_at": "2026-06-13T13:40:00.000Z"
}
```

### 2. Actualizar un Ticket (`PUT/PATCH /api/v1/tickets/:id`)
Permite modificar los atributos de un ticket y avanzar su proceso de soporte técnico.

⚠️ **Reglas de negocio estrictas durante la actualización:**
1. **Asignación requerida para progreso**: No se permite cambiar el estado de un ticket a `'en_progreso'` a menos que tenga un agente técnico asignado (`asignado_a_id`).
2. **Cierre ordenado**: No se puede cambiar el estado de un ticket a `'cerrado'` si su estado anterior es distinto de `'resuelto'` (debe resolverse antes de cerrarse).

#### Ejemplo A: Asignar un técnico y pasarlo a "En Progreso"
```json
{
  "ticket": {
    "asignado_a_id": "usr_juan",
    "estado": "en_progreso"
  }
}
```

#### Ejemplo B: Resolver el ticket para prepararlo para el cierre
```json
{
  "ticket": {
    "estado": "resuelto"
  }
}
```

#### Ejemplo C: Cerrar el ticket (Solo válido si el estado previo era 'resuelto')
```json
{
  "ticket": {
    "estado": "cerrado"
  }
}
```

### 3. Listar Tickets (`GET /api/v1/tickets`)
Obtiene todos los tickets de la base de datos. Soporta query params opcionales para filtrado.
* **URL**: `GET /api/v1/tickets?estado=abierto&prioridad=alta`

---

## 🧪 Ejecución de Pruebas Unitarias e Integración

Rails cuenta con un completo juego de pruebas en MiniTest que validan controladores, modelos y el comportamiento de las APIs.

### Ejecutar todas las pruebas
Para ejecutar rigurosamente toda la suite de pruebas del sistema, usa:
```bash
bin/rails test
```

### Ejecutar un archivo de pruebas específico
Si estás depurando un módulo específico como las pruebas del controlador de tickets:
```bash
bin/rails test test/controllers/api/v1/tickets_controller_test.rb