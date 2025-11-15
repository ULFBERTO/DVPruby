# FactuMarket S.A. - Backend de prueba técnica

Este repositorio contiene 3 microservicios Ruby on Rails (modo API) para la prueba técnica de **FactuMarket S.A.**:

- `customer_service`: Gestión de clientes (Oracle).
- `invoice_service`: Gestión de facturas (Oracle, Clean Architecture).
- `audit_service`: Registro de auditoría (MongoDB).

Además se provee un `docker-compose.yml` para orquestar los servicios y las bases de datos (Oracle y MongoDB).

---

## 1. Requisitos previos

- Docker y Docker Compose instalados.
- (Opcional) Ruby, Bundler y Rails instalados si quieres correr los servicios fuera de Docker.

No necesitas tener Oracle ni MongoDB instalados localmente: se levantan como contenedores `mi-oracle` y `mi-mongo`.

---

## 2. Levantar el entorno con Docker Compose

Desde la raíz del proyecto (`d:\DVP`):

```bash
docker compose up --build
```

Servicios expuestos:

- **customer_service**: `http://localhost:3001`
- **invoice_service**: `http://localhost:3002`
- **audit_service**: `http://localhost:3003`
- **Oracle (mi-oracle)**: `localhost:1521`, servicio `XE`, usuario `system`, password `TuClaveSecretaAqui`
- **MongoDB (mi-mongo)**: `localhost:27017`, base `factumarket_audit_db`

`docker-compose.yml` ya configura las variables de entorno para que los servicios Rails se conecten a estos contenedores.

---

## 3. Estructura de microservicios

### 3.1. customer_service (Clientes)

- **Responsabilidad**: Gestión de clientes.
- **Base de datos**: Oracle (adaptador `oracle_enhanced`).
- **Modelo**: `Cliente` con atributos:
  - `nombre_razon_social`
  - `identificacion`
  - `correo`
  - `direccion`

- **Endpoints REST** (`http://localhost:3001`):
  - `POST /clientes`
  - `GET /clientes/{id}`
  - `GET /clientes`

- **Integración auditoría**: Al crear o consultar un cliente se envía un evento a `audit_service` (`POST /eventos`).

### 3.2. invoice_service (Facturas)

- **Responsabilidad**: Creación y gestión de facturas.
- **Base de datos**: Oracle (adaptador `oracle_enhanced`).
- **Arquitectura**: Clean Architecture, separando:
  - `app/domain` → lógica de dominio (ej. `Facturas::FacturaValidator`).
  - `app/application` → casos de uso (`CreateFactura`, `GetFactura`, `ListFacturas`).
  - `app/infrastructure` → repositorio (`FacturaRepository`) y clientes externos (`CustomerClient`, `AuditClient`).

- **Modelo persistido**: tabla `facturas` a través de `FacturaRecord` con atributos:
  - `cliente_id`
  - `monto_total`
  - `fecha_emision`
  - `detalles`

- **Endpoints REST** (`http://localhost:3002`):
  - `POST /facturas`
  - `GET /facturas/{id}`
  - `GET /facturas?fechaInicio=YYYY-MM-DDTHH:MM:SSZ&fechaFin=YYYY-MM-DDTHH:MM:SSZ`

- **Reglas de dominio**:
  - `monto_total` debe ser `> 0`.
  - `fecha_emision` debe ser una fecha válida (ISO8601).
  - Antes de crear, se consulta `customer_service` (`GET /clientes/{id}`) para validar que `cliente_id` existe.
  - Todas las operaciones (crear y consultar facturas, y listar por rango) se registran en `audit_service`.

- **Pruebas**:
  - Se incluye un spec RSpec para la lógica de dominio: `spec/domain/facturas/factura_validator_spec.rb`.

### 3.3. audit_service (Auditoría)

- **Responsabilidad**: Registrar eventos del sistema.
- **Base de datos**: MongoDB (gem `mongoid`).
- **Modelo**: `EventoAuditoria` con atributos:
  - `servicio_origen`
  - `accion`
  - `timestamp`
  - `datos_request`
  - `datos_response`
  - `id_relacionado` (por ejemplo, `factura_id`)

- **Endpoints REST** (`http://localhost:3003`):
  - `POST /eventos` → endpoint interno para recibir logs.
  - `GET /auditoria/{facturaId}` → consulta eventos por ID de factura.

---

## 4. Configuración de bases de datos

### 4.1. Oracle (customer_service e invoice_service)

Ambos servicios usan el adaptador `oracle_enhanced` y se conectan al contenedor `mi-oracle` configurado en `docker-compose.yml`.

Valores por defecto (se pueden sobreescribir por variables de entorno):

- `ORACLE_HOST=localhost` (en Docker: `mi-oracle`)
- `ORACLE_PORT=1521`
- `ORACLE_DATABASE=XE`
- `ORACLE_USER=system`
- `ORACLE_PASSWORD=TuClaveSecretaAqui`

Estos valores se definen en `config/database.yml` de cada servicio.

### 4.2. MongoDB (audit_service)

`audit_service` usa `mongoid.yml` apuntando por defecto a:

- `factumarket_audit_db` (development)
- host `mi-mongo:27017` cuando corre en Docker.

---

## 5. Ejemplos de cURL

### 5.1. customer_service

**Crear cliente**

```bash
curl -X POST "http://localhost:3001/clientes" \
  -H "Content-Type: application/json" \
  -d '{
    "nombre_razon_social": "Acme S.A.",
    "identificacion": "1234567890",
    "correo": "contacto@acme.com",
    "direccion": "Calle Falsa 123"
  }'
```

**Consultar cliente por ID**

```bash
curl "http://localhost:3001/clientes/1"
```

**Listar clientes**

```bash
curl "http://localhost:3001/clientes"
```

---

### 5.2. invoice_service

**Crear factura**

```bash
curl -X POST "http://localhost:3002/facturas" \
  -H "Content-Type: application/json" \
  -d '{
    "cliente_id": 1,
    "monto_total": 150.75,
    "fecha_emision": "2025-01-01T00:00:00Z",
    "detalles": "{\"items\":[{\"descripcion\":\"Producto 1\",\"cantidad\":1,\"precio\":150.75}]}"
  }'
```

**Consultar factura por ID**

```bash
curl "http://localhost:3002/facturas/1"
```

**Listar facturas por rango de fechas**

```bash
curl "http://localhost:3002/facturas?fechaInicio=2025-01-01T00:00:00Z&fechaFin=2025-12-31T23:59:59Z"
```

---

### 5.3. audit_service

**Registrar evento manualmente (uso interno normalmente)**

```bash
curl -X POST "http://localhost:3003/eventos" \
  -H "Content-Type: application/json" \
  -d '{
    "servicio_origen": "test_client",
    "accion": "operacion_prueba",
    "timestamp": "2025-01-01T00:00:00Z",
    "id_relacionado": "1",
    "datos_request": {"foo": "bar"},
    "datos_response": {"status": "ok"}
  }'
```

**Consultar eventos de auditoría por facturaId**

```bash
curl "http://localhost:3003/auditoria/1"
```

---

## 6. Ejecutar pruebas de dominio (invoice_service)

Dentro del contenedor de `invoice_service` o en la carpeta `invoice_service` con Ruby configurado:

```bash
bundle exec rspec spec/domain/facturas/factura_validator_spec.rb
```

Estas pruebas validan las reglas de dominio de la entidad factura (monto > 0, fecha válida, etc.).

---

## 7. Notas

- Los Dockerfiles que vienen con Rails están orientados a producción; `docker-compose.yml` los reutiliza para levantar los servicios en modo "app". Para desarrollo puro puedes optar por ejecutar `bundle exec rails s` directamente en cada servicio.
- El adaptador Oracle (`activerecord-oracle_enhanced-adapter` + `ruby-oci8`) puede requerir librerías de cliente Oracle adicionales en el entorno donde se construyan las imágenes. Ajusta los Dockerfiles si necesitas instalar el cliente Oracle oficial.
