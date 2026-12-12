/*
  02_ddl_indices.sql
  Índices para la consulta de disponibilidad, la validación de solapamientos
  y la búsqueda de usuarios por identificador de Entra ID.
*/

USE CoworkingReservas;
GO

-- Consulta de disponibilidad y validación de solapamientos por sala y fecha
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'IX_Reservas_Sala_Inicio' AND object_id = OBJECT_ID(N'dbo.Reservas')
)
BEGIN
    CREATE NONCLUSTERED INDEX IX_Reservas_Sala_Inicio
        ON dbo.Reservas (SalaId, FechaInicio)
        INCLUDE (FechaFin, Estado);
END
GO

-- Búsqueda de usuario local por oid de Entra ID; cada identidad es única
IF NOT EXISTS (
    SELECT 1 FROM sys.indexes
    WHERE name = N'UX_Usuarios_EntraObjectId' AND object_id = OBJECT_ID(N'dbo.Usuarios')
)
BEGIN
    CREATE UNIQUE NONCLUSTERED INDEX UX_Usuarios_EntraObjectId
        ON dbo.Usuarios (EntraObjectId);
END
GO
