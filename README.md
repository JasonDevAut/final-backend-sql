# coworking-bbdd

Repositorio 2 del examen: base de datos SQL Server del sistema de reservas de un coworking.

## Contenido

| Archivo | Tipo | Descripción |
|---|---|---|
| `scripts/01_ddl_tablas.sql` | DDL | Tablas `Usuarios`, `Salas` y `Reservas` con claves y restricciones |
| `scripts/02_ddl_indices.sql` | DDL | Índices de disponibilidad y de `Usuarios.EntraObjectId` |
| `scripts/03_ddl_sp_registrar_reserva.sql` | DDL | Stored procedure `usp_RegistrarReserva` |
| `scripts/04_dml_carga_inicial.sql` | DML | Carga inicial: salas, usuarios y reservas de ejemplo |
| `diagrama/` | Imagen | Diagrama entidad-relación generado desde SSMS |

## Orden de ejecución

Ejecutar los scripts en este orden, sobre una base de datos vacía llamada `CoworkingReservas`:

1. `01_ddl_tablas.sql`
2. `02_ddl_indices.sql`
3. `03_ddl_sp_registrar_reserva.sql`
4. `04_dml_carga_inicial.sql`

El script `01` crea la base de datos si no existe.

## Ejecución desde línea de comandos

```bash
sqlcmd -S localhost,1433 -U sa -P "<password>" -C -i scripts/01_ddl_tablas.sql
sqlcmd -S localhost,1433 -U sa -P "<password>" -C -i scripts/02_ddl_indices.sql
sqlcmd -S localhost,1433 -U sa -P "<password>" -C -i scripts/03_ddl_sp_registrar_reserva.sql
sqlcmd -S localhost,1433 -U sa -P "<password>" -C -i scripts/04_dml_carga_inicial.sql
```

La contraseña nunca se guarda en el repositorio.

## Reglas de negocio en la base de datos

- Las fechas se guardan en **hora local del coworking** (`DATETIME2(0)`, sin zona horaria). La API convierte antes de llamar al procedimiento.
- Franja de operación: 07:00 a 22:00.
- Duración de una reserva: de 30 minutos a 4 horas.
- Una reserva no puede solaparse con otra activa de la misma sala.
- Las salas inactivas no aceptan reservas.

## Códigos de retorno de `usp_RegistrarReserva`

| `@Codigo` | Significado |
|---|---|
| 0 | Reserva registrada |
| 400 | Horario inválido (orden de fechas, duración o franja) |
| 404 | Sala no existe |
| 409 | Horario ocupado por otra reserva activa |
| 422 | Sala inactiva |

## Documentación adicional

- [Levantar la base de datos en otra PC](docs/levantar-en-otra-pc.md): SQL Server con Docker, carga automática de los scripts y conexión desde herramientas.
