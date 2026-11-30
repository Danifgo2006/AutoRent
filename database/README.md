# AutoRent - Base de datos

Base de datos de **AutoRent**, una web de alquiler de coches.
Proyecto de UF1 Projectes - Fase 1 - PR2.

Autores: Xan, Julen, Hugo, Derek, Felipe

La base de datos es **PostgreSQL 16** y se levanta con **Docker**.

## Estructura del proyecto

```
DB_Autorent/
├── docker-compose.yml           # contenedor de PostgreSQL
├── init/
│   ├── 01_schema.sql            # crea los tipos, tablas, restricciones e índices
│   └── 02_insert_data.sql       # inserta los datos de prueba
├── queries/
│   └── 01_common_queries.sql    # consultas típicas de la web
├── diagram/
│   └── BD_diagram.webp          # diagrama del modelo relacional
├── Documentacion_DB.pdf         # documentación de la base de datos
└── README.md
```

## Requisitos

- Docker y Docker Compose (por ejemplo Docker Desktop)

## Crear la base de datos en local

Desde la carpeta `DB_Autorent`:

```bash
docker compose up -d
```

Esto descarga la imagen `postgres:16` y crea el contenedor `rentacar_postgres`.

La carpeta `init/` está montada en `/docker-entrypoint-initdb.d`, así que la primera vez que arranca el contenedor PostgreSQL ejecuta solo los scripts en orden alfabético:

1. `01_schema.sql` crea las tablas.
2. `02_insert_data.sql` mete los datos de prueba.

Los datos se guardan en el volumen `postgres_data`, así que no se pierden al parar el contenedor.

> Los scripts de `init/` **solo se ejecutan la primera vez**, cuando el volumen está vacío. Si se cambia algo en los `.sql` hay que borrar el volumen y volver a arrancar:
>
> ```bash
> docker compose down -v
> docker compose up -d
> ```

Para parar el contenedor sin borrar los datos:

```bash
docker compose down
```

## Datos de conexión

| Campo         | Valor       |
| ------------- | ----------- |
| Host          | `localhost` |
| Puerto        | `5432`      |
| Base de datos | `autorent`  |
| Usuario       | `admin`     |
| Contraseña    | `1234`      |

Se puede conectar con cualquier cliente (DBeaver, pgAdmin, la extensión de VS Code...) o desde la terminal:

```bash
docker exec -it rentacar_postgres psql -U admin -d autorent
```

Comandos útiles dentro de `psql`: `\dt` lista las tablas, `\d cars` muestra una tabla, `\q` sale.

> El puerto 5432 tiene que estar libre. Si ya hay un PostgreSQL instalado en el ordenador, hay que pararlo o cambiar el puerto en `docker-compose.yml` (por ejemplo `"5433:5432"`).

## Comprobar que funciona

Ejecutar todas las consultas de prueba:

```bash
# Linux / Mac / Git Bash
docker exec -i rentacar_postgres psql -U admin -d autorent < queries/01_common_queries.sql

# PowerShell
Get-Content queries/01_common_queries.sql | docker exec -i rentacar_postgres psql -U admin -d autorent
```

O una consulta suelta:

```bash
docker exec -it rentacar_postgres psql -U admin -d autorent -c "SELECT * FROM branches;"
```

## Modelo de datos

Diagrama: `diagram/BD_diagram.webp` (hecho con [drawSQL](https://drawsql.app/teams/julen-workspace/diagrams/autorent-schema-bien)).

Reglas de nombres: en inglés, tablas en plural, columnas en singular y un `id` autogenerado (`BIGINT GENERATED ALWAYS AS IDENTITY`) en cada tabla.

| Tabla            | Para qué sirve                                                                                                                                    |
| ---------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| `users`          | Clientes y administradores. Los clientes tienen que tener documento, carnet de conducir, fecha de nacimiento, teléfono y dirección; los admin no. |
| `branches`       | Sucursales donde se recogen y devuelven los coches (dirección, horario y coordenadas).                                                            |
| `car_categories` | Categorías de coche (Pequeño, Compacto, SUV...).                                                                                                  |
| `car_models`     | Modelos: marca, combustible, cambio, plazas, maletero, precio por día y fianza.                                                                   |
| `cars`           | Cada coche físico: modelo, sucursal donde está, matrícula, kilómetros y si está disponible.                                                       |
| `reservations`   | Reservas: cliente, coche, sucursal de recogida y devolución, fechas, estado y precio acordado.                                                    |
| `payments`       | Pagos de cada reserva (alquiler, fianza y devolución de fianza). Idea extra para más adelante.                                                    |
| `email_logs`     | Registro de emails enviados a los usuarios. Idea extra para más adelante.                                                                         |

Restricciones principales:

- Tipos `ENUM` para los campos con valores fijos (rol, documento, combustible, cambio, estados...).
- Claves foráneas entre todas las tablas relacionadas.
- `UNIQUE` en email, documento, matrícula, nombre de sucursal, categoría, marca + modelo y referencia de pago.
- `CHECK` en horarios, coordenadas, precios, kilómetros, fechas de la reserva, etc.
- Un mismo coche **no puede tener dos reservas que se solapen** en fechas (extensión `btree_gist` + `EXCLUDE`). Las reservas canceladas no cuentan.

Más detalle en `Documentacion_DB.pdf`.

## Datos de prueba

`02_insert_data.sql` mete:

- 8 usuarios (2 admin y 6 clientes)
- 4 sucursales (Barcelona Sants, Barcelona Aeropuerto, Girona y Tarragona)
- 5 categorías, 8 modelos y 12 coches (uno en el taller)
- 9 reservas con todos los estados
- 16 pagos y 12 emails

Los `password_hash`, DNI, teléfonos y direcciones son inventados, solo para pruebas.

## Consultas

`queries/01_common_queries.sql` tiene las consultas más típicas de la web, separadas en:

1. Catálogo (modelos, filtros, sucursales)
2. Disponibilidad (coches libres en una sucursal entre dos fechas)
3. Usuarios (login, perfil, carnets caducados)
4. Reservas (mis reservas, detalle con pagos, recogidas de hoy, coches alquilados, pendientes)
5. Acciones (crear reserva, cambiar estado, devolver coche, taller). Están comentadas para no modificar datos al ejecutar el archivo entero.
6. Administración / informes (coches por sucursal, ingresos, modelos más alquilados, fianzas sin devolver, pagos y emails fallidos)

Los valores de ejemplo (ids, fechas, emails) cuadran con los datos de prueba.
