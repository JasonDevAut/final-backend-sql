# Levantar la base de datos en otra PC

Pasos para tener SQL Server con la base `CoworkingReservas` lista, desde cero, usando Docker. No hace falta instalar SQL Server ni ninguna herramienta de base de datos en la máquina.

## Requisitos

- **Docker** instalado y funcionando:
  - Windows: Docker Desktop con WSL 2 activado.
  - Linux o WSL: Docker Engine. Comprueba con `docker version`.
- **Git**, para clonar el repositorio.
- Al menos **2 GB de RAM libres** para SQL Server.
- Puerto **1433** libre en la máquina. Si ya tienes otro SQL Server o el proyecto `coworking-api` corriendo, ver la sección "Problemas comunes".

## Paso 1: clonar el repositorio

```bash
git clone https://github.com/<usuario>/coworking-bbdd.git
cd coworking-bbdd
```

## Paso 2: crear el archivo `.env`

Copia la plantilla y completa la contraseña:

```bash
cp .env.example .env
```

Abre `.env` y escribe una contraseña en `MSSQL_SA_PASSWORD`. Debe cumplir la política de SQL Server:
- Mínimo 8 caracteres.
- Mayúsculas, minúsculas, números y símbolos.

Ejemplo de formato: `Coworking2026!Segura`. No uses esa contraseña literal.

El archivo `.env` no se sube a GitHub. Guarda esa contraseña, la necesitarás para conectarte y para `coworking-api`.

## Paso 3: levantar la base de datos

```bash
docker compose up -d
```

Este comando hace tres cosas, en orden:
1. Descarga la imagen de SQL Server 2022 la primera vez (tarda unos minutos).
2. Arranca el servidor y espera a que responda.
3. Ejecuta una sola vez los cuatro scripts de `scripts/`: tablas, índices, procedimiento `usp_RegistrarReserva` y carga inicial.

## Paso 4: comprobar que la carga terminó

```bash
docker compose logs init
docker inspect -f '{{.State.Status}} exit={{.State.ExitCode}}' coworking-bbdd-init
```

Debe aparecer `exited exit=0`. Si aparece otro código, revisa los logs del paso anterior.

Para verificar los datos, ejecuta:

```bash
docker exec -e SQLCMDPASSWORD="<tu contraseña>" coworking-bbdd-sql \
  /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -C -Q \
  "USE CoworkingReservas; SELECT COUNT(*) AS Salas FROM dbo.Salas; SELECT COUNT(*) AS Usuarios FROM dbo.Usuarios; SELECT COUNT(*) AS Reservas FROM dbo.Reservas;"
```

Resultado esperado: 4 salas, 2 usuarios y 3 reservas.

## Conectarte desde tu herramienta

Usa estos datos en SQL Server Management Studio, Azure Data Studio o DBeaver:

| Campo | Valor |
|---|---|
| Servidor | `localhost,1433` (o el puerto de `SQL_PORT`) |
| Autenticación | SQL Server |
| Usuario | `sa` |
| Contraseña | La que escribiste en `.env` |
| Base de datos | `CoworkingReservas` |
| Certificado | Confiar en el certificado del servidor |

## Volver a cargar desde cero

Para borrar todos los datos y repetir la carga:

```bash
docker compose down -v
docker compose up -d
```

`down -v` elimina el volumen con los datos. Sin `-v`, `docker compose down` detiene los contenedores y conserva los datos.

Para volver a ejecutar solo la carga sobre una base que ya existe, sin borrar nada:

```bash
docker compose run --rm init
```

Los scripts son re-ejecutables: no duplican filas ni fallan si la base ya existe.

## Problemas comunes

| Síntoma | Causa | Solución |
|---|---|---|
| `Bind for 0.0.0.0:1433 failed: port is already allocated` | Otro SQL Server o el contenedor de `coworking-api` usa el puerto. | Detén el otro (`docker ps` para verlo) o cambia `SQL_PORT` en `.env` a otro valor, por ejemplo `1434`. |
| `coworking-bbdd-init` termina con error de login | La contraseña de `.env` no coincide con la de la base ya creada. | Escribe la misma contraseña original, o borra los datos con `docker compose down -v` y levanta de nuevo. |
| `MSSQL_SA_PASSWORD` no está definido | Falta el archivo `.env` o la variable está vacía. | Repite el paso 2. |
| SQL Server se cierra al arrancar | Poca memoria disponible. | Libera RAM o cierra otras aplicaciones; necesita 2 GB. |
| En Windows falla con "Docker Desktop is not running" | Docker Desktop no está abierto. | Ábrelo y espera a que diga que está en ejecución. |

## Usar la base desde `coworking-api`

En `coworking-api/.env`, usa estos valores:

```
SQL_SERVER_HOST=localhost
SQL_SERVER_PORT=1433
SQL_SERVER_DATABASE=CoworkingReservas
SQL_SERVER_USER=sa
SQL_SERVER_PASSWORD=<la misma contraseña de este .env>
```

No ejecutes los dos `docker compose up` a la vez en la misma máquina, porque ambos usan el puerto 1433. Si quieres tenerlos juntos, cambia `SQL_PORT` en uno de ellos y ajusta `SQL_SERVER_PORT` en la API.
