/*
  04_dml_carga_inicial.sql
  Carga inicial de datos de ejemplo. Es re-ejecutable: cada fila se inserta
  solo si no existe, así que volver a correrlo no duplica datos.

  Notas:
  - Los EntraObjectId de los usuarios son placeholders. Reemplazarlos por los
    oid reales de los usuarios de prueba creados en Entra ID (tarea 4.1).
  - La sala 'Sala Delta' queda inactiva a propósito, para probar el código 422.
  - Las reservas son de enero de 2027, en fechas futuras y sin solapamientos.
*/

USE CoworkingReservas;
GO

-- ============================================================
-- Salas
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM dbo.Salas WHERE Nombre = N'Sala Atlas')
    INSERT INTO dbo.Salas (Nombre, Capacidad, Ubicacion, Activa)
    VALUES (N'Sala Atlas', 8, N'Piso 2', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Salas WHERE Nombre = N'Sala Boreal')
    INSERT INTO dbo.Salas (Nombre, Capacidad, Ubicacion, Activa)
    VALUES (N'Sala Boreal', 4, N'Piso 1', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Salas WHERE Nombre = N'Sala Cénit')
    INSERT INTO dbo.Salas (Nombre, Capacidad, Ubicacion, Activa)
    VALUES (N'Sala Cénit', 12, N'Piso 3', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.Salas WHERE Nombre = N'Sala Delta')
    INSERT INTO dbo.Salas (Nombre, Capacidad, Ubicacion, Activa)
    VALUES (N'Sala Delta', 6, N'Piso 1', 0);
GO

-- ============================================================
-- Usuarios de prueba (EntraObjectId = placeholder, ver nota arriba)
-- ============================================================
IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE EntraObjectId = N'00000000-0000-0000-0000-000000000001')
    INSERT INTO dbo.Usuarios (EntraObjectId, Correo, Nombre, Rol)
    VALUES (N'00000000-0000-0000-0000-000000000001', N'admin.prueba@coworking.local', N'Administrador de prueba', N'Admin');

IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE EntraObjectId = N'00000000-0000-0000-0000-000000000002')
    INSERT INTO dbo.Usuarios (EntraObjectId, Correo, Nombre, Rol)
    VALUES (N'00000000-0000-0000-0000-000000000002', N'usuario.prueba@coworking.local', N'Usuario de prueba', N'Usuario');
GO

-- ============================================================
-- Reservas de ejemplo (fechas futuras, sin solapamientos)
-- ============================================================
DECLARE @Admin INT = (SELECT Id FROM dbo.Usuarios WHERE EntraObjectId = N'00000000-0000-0000-0000-000000000001');
DECLARE @Usuario INT = (SELECT Id FROM dbo.Usuarios WHERE EntraObjectId = N'00000000-0000-0000-0000-000000000002');
DECLARE @Atlas INT = (SELECT Id FROM dbo.Salas WHERE Nombre = N'Sala Atlas');
DECLARE @Cenit INT = (SELECT Id FROM dbo.Salas WHERE Nombre = N'Sala Cénit');

IF NOT EXISTS (SELECT 1 FROM dbo.Reservas WHERE SalaId = @Atlas AND FechaInicio = '2027-01-18T09:00:00')
    INSERT INTO dbo.Reservas (SalaId, UsuarioId, FechaInicio, FechaFin, Proposito, Estado)
    VALUES (@Atlas, @Usuario, '2027-01-18T09:00:00', '2027-01-18T10:00:00', N'Reunión de equipo', N'Activa');

IF NOT EXISTS (SELECT 1 FROM dbo.Reservas WHERE SalaId = @Atlas AND FechaInicio = '2027-01-18T11:00:00')
    INSERT INTO dbo.Reservas (SalaId, UsuarioId, FechaInicio, FechaFin, Proposito, Estado)
    VALUES (@Atlas, @Admin, '2027-01-18T11:00:00', '2027-01-18T12:30:00', N'Entrevista', N'Activa');

IF NOT EXISTS (SELECT 1 FROM dbo.Reservas WHERE SalaId = @Cenit AND FechaInicio = '2027-01-19T14:00:00')
    INSERT INTO dbo.Reservas (SalaId, UsuarioId, FechaInicio, FechaFin, Proposito, Estado)
    VALUES (@Cenit, @Usuario, '2027-01-19T14:00:00', '2027-01-19T15:00:00', N'Capacitación', N'Activa');
GO
