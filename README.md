# EventPass — Microservicio de Tickets

Microservicio REST de **EventPass** encargado de la **emisión, consulta, validación, anulación y eliminación de tickets**.

El servicio está desarrollado con **Java 21**, **Spring Boot 4.1.1**, **Spring Data JPA**, **Hibernate** y **Jakarta Bean Validation**.

Forma parte del proyecto académico **EventPass**, desarrollado para la asignatura **Java: Diseño y Construcción de Soluciones Nativas en Nube (JVY0101)**.

---

## 1. Funcionalidades

El microservicio permite:

- Emitir uno o varios tickets asociados a una orden.
- Consultar todos los tickets registrados.
- Consultar tickets por ID.
- Consultar tickets asociados a un comprador.
- Consultar tickets asociados a una orden.
- Generar códigos de acceso únicos.
- Validar un ticket mediante su código de acceso.
- Cambiar el estado de un ticket de `EMITIDO` a `UTILIZADO`.
- Anular tickets que todavía se encuentren emitidos.
- Eliminar tickets que todavía estén en estado `EMITIDO`.
- Evitar la emisión repetida de tickets para una misma orden.
- Aplicar bloqueos pesimistas en operaciones sensibles.
- Persistir información mediante una base de datos MySQL en el entorno Docker.
- Ejecutarse como parte del entorno Docker Compose de EventPass.

> El servicio administra los tickets utilizando los identificadores de orden, evento y comprador recibidos en las solicitudes. En la implementación documentada no se realizan llamadas directas a otros microservicios para verificar esos recursos.

---

## 2. Tecnologías utilizadas

| Tecnología | Uso |
|---|---|
| Java 21 | Lenguaje principal |
| Spring Boot 4.1.1 | Framework de aplicación |
| Spring Web MVC | Exposición de API REST |
| Spring Data JPA | Persistencia y repositorios |
| Hibernate | ORM |
| Jakarta Bean Validation | Validación de solicitudes |
| MySQL | Base de datos del entorno Docker |
| Maven / Maven Wrapper | Compilación, pruebas y empaquetado |
| Docker | Contenerización |
| Docker Compose | Ejecución conjunta de los servicios |
| JUnit / Spring Boot Test | Pruebas automatizadas |
| Postman | Pruebas manuales de los endpoints |

---

## 3. Arquitectura del proyecto

El proyecto está organizado en capas.

```text id="1o6z2x"
ep-ms-java-tickets/
├── .mvn/
├── mvnw
├── mvnw.cmd
├── pom.xml
├── Dockerfile
│
├── src/
│   ├── main/
│   │   ├── java/
│   │   │   └── com/alonsoravanalrubenvelazquez/
│   │   │       └── ep_ms_java_tickets/
│   │   │
│   │   │           ├── controller/
│   │   │           │   └── TicketRestController.java
│   │   │           │
│   │   │           ├── model/
│   │   │           │   ├── Ticket.java
│   │   │           │   └── dto/
│   │   │           │       └── EmitirTicketsRequest.java
│   │   │           │
│   │   │           ├── repository/
│   │   │           │   └── TicketRepository.java
│   │   │           │
│   │   │           ├── service/
│   │   │           │   ├── TicketService.java
│   │   │           │   └── TicketServiceImpl.java
│   │   │           │
│   │   │           └── EpMsJavaTicketsApplication.java
│   │   │
│   │   └── resources/
│   │       └── application.properties
│   │
│   └── test/
│
└── README.md
```

### Responsabilidad de las capas

- **Controller:** expone los endpoints HTTP.
- **Service:** implementa las reglas de negocio.
- **Repository:** accede a la base de datos mediante Spring Data JPA.
- **Model:** representa la entidad `Ticket`.
- **DTO:** representa los datos necesarios para emitir tickets.

---

## 4. Modelo de datos

La entidad principal es:

```text id="bl6v03"
Ticket
```

Se almacena en la tabla:

```text id="ftwjfb"
tickets
```

### Campos

| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `Long` | Identificador del ticket |
| `ordenId` | `Long` | ID de la orden |
| `eventoId` | `Long` | ID del evento |
| `compradorId` | `Long` | ID del comprador |
| `numeroEntrada` | `Integer` | Número del ticket dentro de la orden |
| `codigoAcceso` | `String` | Código UUID único |
| `estado` | `EstadoTicket` | Estado actual |
| `fechaEmision` | `LocalDateTime` | Fecha de creación |
| `fechaUso` | `LocalDateTime` | Fecha de validación |

Los identificadores de orden, evento y comprador se almacenan como valores numéricos.

No corresponden a relaciones JPA con entidades pertenecientes a otros microservicios.

---

## 5. Estados de un ticket

Los tickets pueden encontrarse en alguno de los siguientes estados:

```text id="s60xpl"
EMITIDO
UTILIZADO
ANULADO
```

El flujo normal es:

```text id="e35j9m"
EMITIDO
  |
  ├──────────────> UTILIZADO
  |
  └──────────────> ANULADO
```

Un ticket utilizado o anulado no puede volver al estado `EMITIDO`.

---

## 6. Reglas de negocio

### Emisión

Para emitir tickets se requieren:

```text id="gkv6ru"
ordenId
eventoId
compradorId
cantidad
```

Todos los valores deben ser válidos y mayores que cero.

La cantidad determina el número de tickets generados.

Por ejemplo:

```text id="hw3d2v"
cantidad = 3
```

genera:

```text id="p62jq6"
numeroEntrada 1
numeroEntrada 2
numeroEntrada 3
```

Todos comienzan con estado:

```text id="asbzn3"
EMITIDO
```

---

### Reemisión

Si ya existen tickets asociados a una misma `ordenId`, una nueva emisión se rechaza.

Respuesta:

```text id="9ht81r"
409 Conflict
```

---

### Validación

Un ticket únicamente puede validarse si está:

```text id="6ck4jj"
EMITIDO
```

Después de validarlo cambia a:

```text id="r8nzl6"
UTILIZADO
```

y se registra:

```text id="u8m0st"
fechaUso
```

---

### Anulación

Un ticket solo puede anularse si se encuentra:

```text id="y1w5ab"
EMITIDO
```

El nuevo estado será:

```text id="xjgc1c"
ANULADO
```

---

### Eliminación

Únicamente pueden eliminarse físicamente tickets que sigan en estado:

```text id="nifws4"
EMITIDO
```

---

### Concurrencia

Las operaciones sensibles utilizan bloqueos:

```text id="ppixug"
PESSIMISTIC_WRITE
```

Esto permite reducir conflictos cuando dos operaciones intentan modificar simultáneamente un mismo ticket.

---

## 7. Requisitos

Para trabajar con el proyecto se recomienda:

- JDK 21.
- Git.
- Docker Desktop.
- Docker Compose.
- Maven o Maven Wrapper.
- Postman.

Comprobar Java:

```bash id="m3sow6"
java -version
```

Comprobar Docker:

```bash id="5egp2k"
docker version
```

---

## 8. Clonar el repositorio

```bash id="ahkzcd"
git clone https://github.com/AlonsoRavanal/ep-ms-java-tickets.git
```

Ingresar al repositorio:

```bash id="86xcpt"
cd ep-ms-java-tickets
```

---

## 9. Compilación

En Windows:

```cmd id="7avc61"
mvnw.cmd clean package
```

En Linux/macOS:

```bash id="g4t7a7"
./mvnw clean package
```

Una compilación correcta genera un JAR dentro de:

```text id="w6e481"
target/
```

También se pueden ejecutar únicamente las pruebas:

```cmd id="e03cw6"
mvnw.cmd test
```

---

## 10. Ejecución local

El microservicio utiliza:

```text id="ec3ixq"
Puerto: 8084
```

URL base:

```text id="93tif2"
http://localhost:8084
```

En Windows:

```cmd id="sq5o46"
mvnw.cmd spring-boot:run
```

En Linux/macOS:

```bash id="3l9nhf"
./mvnw spring-boot:run
```

---

## 11. Ejecución con Docker Compose

EventPass dispone de un archivo `docker-compose.yml` general que permite ejecutar todos los microservicios junto con sus bases de datos.

Los componentes relacionados con Tickets son:

```text id="qcd46k"
tickets
mysql-tickets
```

El microservicio se publica en:

```text id="amwh1l"
8084:8084
```

Para levantar el entorno completo, desde el repositorio de infraestructura:

```bash id="8uy7m9"
docker compose up -d
```

Comprobar:

```bash id="4762ok"
docker compose ps
```

Una ejecución correcta debe mostrar:

```text id="cjyu3g"
eventpass-tickets-1         Up
eventpass-mysql-tickets-1   Up (healthy)
```

Para detenerlo:

```bash id="o4v7kb"
docker compose down
```

---

## 12. Persistencia con MySQL

En el entorno Docker, Tickets utiliza una base de datos MySQL independiente.

Servicio:

```text id="vy9f37"
mysql-tickets
```

La separación de persistencia entre los microservicios es:

```text id="ish1ka"
Usuarios → mysql-usuarios
Eventos  → mysql-eventos
Órdenes  → mysql-ordenes
Tickets  → mysql-tickets
```

Los parámetros de conexión se proporcionan mediante la configuración del entorno Docker y Spring Boot.

Las credenciales reales no deben incluirse directamente en el repositorio.

---

## 13. Endpoints REST

URL base:

```text id="yqn3j6"
http://localhost:8084/api/tickets
```

| Método | Endpoint | Función |
|---|---|---|
| `GET` | `/api/tickets` | Listar todos los tickets |
| `GET` | `/api/tickets/{id}` | Obtener ticket por ID |
| `GET` | `/api/tickets/comprador/{compradorId}` | Buscar tickets por comprador |
| `GET` | `/api/tickets/orden/{ordenId}` | Buscar tickets por orden |
| `POST` | `/api/tickets/emitir` | Emitir tickets |
| `PUT` | `/api/tickets/validar/{codigo}` | Validar código |
| `PUT` | `/api/tickets/{id}/anular` | Anular ticket |
| `DELETE` | `/api/tickets/{id}` | Eliminar ticket |

No existe un endpoint genérico para editar todos los atributos de un ticket.

Los cambios de estado se realizan mediante las operaciones específicas de validación y anulación.

---

## 14. Emitir tickets

```http id="2zk9uw"
POST http://localhost:8084/api/tickets/emitir
```

Body:

```json id="gsvq1r"
{
  "ordenId": 1001,
  "eventoId": 501,
  "compradorId": 1,
  "cantidad": 3
}
```

Resultado esperado:

```text id="ot2b13"
201 Created
```

La respuesta debería contener tres tickets.

Ejemplo conceptual:

```text id="2dmnt0"
Ticket 1 → EMITIDO
Ticket 2 → EMITIDO
Ticket 3 → EMITIDO
```

Cada ticket tendrá además un `codigoAcceso` único.

> Los IDs utilizados son valores de ejemplo. El microservicio no verifica directamente que dichos IDs existan en los demás servicios.

---

## 15. Consultar tickets

### Todos los tickets

```http id="19a6qi"
GET http://localhost:8084/api/tickets
```

### Por ID

```http id="ukb1o3"
GET http://localhost:8084/api/tickets/1
```

### Por orden

```http id="fb2pak"
GET http://localhost:8084/api/tickets/orden/1001
```

### Por comprador

```http id="t7fx5q"
GET http://localhost:8084/api/tickets/comprador/1
```

Resultado habitual:

```text id="siud3h"
200 OK
```

Un ID inexistente devuelve:

```text id="rpuaym"
404 Not Found
```

---

## 16. Validar un ticket

Después de emitir un ticket, copiar el valor:

```text id="dm7gsl"
codigoAcceso
```

Ejecutar:

```http id="vfgrks"
PUT http://localhost:8084/api/tickets/validar/{codigoAcceso}
```

No requiere body.

Resultado esperado:

```text id="3lsh72"
200 OK
```

El estado debe cambiar:

```text id="zt5r6c"
EMITIDO → UTILIZADO
```

y se registra `fechaUso`.

Si se intenta validar nuevamente:

```text id="xg2pz6"
409 Conflict
```

---

## 17. Anular un ticket

Seleccionar un ticket que todavía se encuentre en estado:

```text id="y5cpi8"
EMITIDO
```

Ejecutar:

```http id="b0gr89"
PUT http://localhost:8084/api/tickets/{id}/anular
```

Resultado esperado:

```text id="6dnamj"
200 OK
```

Estado:

```text id="3gpq65"
ANULADO
```

Una segunda anulación debe producir:

```text id="yn31id"
409 Conflict
```

---

## 18. Eliminar un ticket

Para eliminar un ticket que siga en estado `EMITIDO`:

```http id="e3y3el"
DELETE http://localhost:8084/api/tickets/{id}
```

Resultado esperado:

```text id="pzf87b"
204 No Content
```

Una consulta posterior:

```http id="t0rhqg"
GET http://localhost:8084/api/tickets/{id}
```

debería devolver:

```text id="9drtx2"
404 Not Found
```

No se pueden eliminar tickets que ya estén:

```text id="69t1ua"
UTILIZADOS
```

o:

```text id="203y2t"
ANULADOS
```

En esos casos se espera:

```text id="i5z0wk"
409 Conflict
```

---

## 19. Validaciones de emisión

El DTO de emisión utiliza Jakarta Bean Validation.

### Cantidad negativa

```json id="5i1m3j"
{
  "ordenId": 1002,
  "eventoId": 501,
  "compradorId": 1,
  "cantidad": -2
}
```

Resultado esperado:

```text id="wbdhfj"
400 Bad Request
```

---

### Cantidad nula

```json id="a18x60"
{
  "ordenId": 1003,
  "eventoId": 501,
  "compradorId": 1,
  "cantidad": null
}
```

Resultado esperado:

```text id="l62yxw"
400 Bad Request
```

---

### Orden ya emitida

Si se vuelve a enviar una emisión para una `ordenId` que ya tiene tickets:

```text id="qptojx"
409 Conflict
```

---

### Código inexistente

```http id="pl1hfc"
PUT http://localhost:8084/api/tickets/validar/codigo-inexistente
```

Resultado esperado:

```text id="kzqonj"
404 Not Found
```

---

## 20. Códigos de respuesta

| Código | Significado |
|---|---|
| `200 OK` | Consulta, validación o anulación correcta |
| `201 Created` | Tickets emitidos correctamente |
| `204 No Content` | Ticket eliminado |
| `400 Bad Request` | Solicitud inválida |
| `404 Not Found` | Ticket o código inexistente |
| `409 Conflict` | Operación incompatible con el estado actual |

---

## 21. Docker

El repositorio incluye un `Dockerfile` para generar la imagen del microservicio.

Construcción:

```bash id="nkjewd"
docker build -t eventpass-tickets:1.0 .
```

Posteriormente puede utilizarse desde el `docker-compose.yml` general de EventPass.

Comprobar:

```bash id="3ur9cf"
docker ps
```

El servicio debe aparecer exponiendo:

```text id="acwpvk"
0.0.0.0:8084->8084/tcp
```

---

## 22. Pruebas

El proyecto incluye pruebas automatizadas de Spring Boot.

Ejecutar:

```cmd id="8sr17d"
mvnw.cmd test
```

Para ejecutar compilación y pruebas conjuntamente:

```cmd id="4ixg75"
mvnw.cmd clean verify
```

O generar el paquete:

```cmd id="8sz55y"
mvnw.cmd clean package
```

Un resultado correcto debe terminar con:

```text id="5vvkht"
BUILD SUCCESS
```

---

## 23. Seguridad

Las solicitudes deben validarse antes de modificar el estado de los tickets.

Las operaciones de negocio restringen los cambios permitidos según el estado actual de cada entrada.

No deben almacenarse en el repositorio:

- Contraseñas reales.
- Tokens.
- Credenciales AWS.
- Secretos.
- Variables sensibles.

> Este README no afirma que exista autenticación o autorización HTTP en el microservicio si dicha configuración no está implementada en el código vigente.

---

## 24. Control de versiones

El proyecto utiliza una estructura basada en:

```text id="cxu2c4"
main
└── develop
    └── feature/*
```

### Ramas

- `main`: versión estable.
- `develop`: rama de integración.
- `feature/*`: funcionalidades o modificaciones específicas.

Ejemplos:

```text id="ffm2x8"
feature/emision-tickets
feature/validacion-ticket
feature/docker
```

Los cambios pueden incorporarse mediante Pull Requests:

```text id="elvv8r"
feature/*
    ↓
develop
    ↓
main
```

---

## 25. Integración con EventPass

Tickets forma parte del conjunto de microservicios:

```text id="vbmy1j"
EventPass
│
├── Autenticación y Usuarios :8081
├── Eventos                  :8082
├── Órdenes                  :8083
└── Tickets                  :8084
```

Durante el desarrollo local, Docker Compose permite levantar los cuatro microservicios junto con sus respectivas bases de datos MySQL.

El repositorio de infraestructura contiene la configuración común necesaria para ejecutar este entorno.

---

## 26. Repositorios relacionados

La solución EventPass está distribuida en:

- Microservicio de Autenticación y Usuarios.
- Microservicio de Eventos.
- Microservicio de Órdenes.
- Microservicio de Tickets.
- Repositorio de infraestructura, Docker Compose y función serverless.

---

## Proyecto académico

**Proyecto:** EventPass  
**Microservicio:** Tickets  
**Asignatura:** Java: Diseño y Construcción de Soluciones Nativas en Nube — JVY0101
