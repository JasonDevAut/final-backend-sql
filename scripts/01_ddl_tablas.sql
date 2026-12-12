/*
  01_ddl_tablas.sql
  Crea la base de datos y las tablas del sistema de reservas de coworking.
  Las fechas se guardan en hora local del coworking (sin zona horaria).
*/

IF DB_ID(N'CoworkingReservas') IS NULL
    CREATE DATABASE CoworkingReservas;
GO

USE CoworkingReservas;
GO

-- ============================================================
-- Usuarios: identidades locales aprovisionadas desde Entra ID
-- ============================================================
IF OBJECT_ID(N'dbo.Usuarios', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Usuarios
    (
        Id              INT IDENTITY(1,1)  NOT NULL,
        EntraObjectId   NVARCHAR(36)       NOT NULL,   -- claim 'oid' del token de Entra ID (GUID)
        Correo          NVARCHAR(255)      NOT NULL,
        Nombre          NVARCHAR(150)      NOT NULL,
        Rol             NVARCHAR(20)       NOT NULL,
        CONSTRAINT PK_Usuarios PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT CK_Usuarios_Rol CHECK (Rol IN (N'Admin', N'Usuario'))
    );
END
GO

-- ============================================================
-- Salas: salas de reuniones del coworking
-- ============================================================
IF OBJECT_ID(N'dbo.Salas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Salas
    (
        Id          INT IDENTITY(1,1)  NOT NULL,
        Nombre      NVARCHAR(100)      NOT NULL,
        Capacidad   INT                NOT NULL,
        Ubicacion   NVARCHAR(150)      NOT NULL,
        Activa      BIT                NOT NULL CONSTRAINT DF_Salas_Activa DEFAULT (1),
        CONSTRAINT PK_Salas PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT UQ_Salas_Nombre UNIQUE (Nombre),
        CONSTRAINT CK_Salas_Capacidad CHECK (Capacidad > 0)
    );
END
GO

-- ============================================================
-- Reservas: reservas de salas por usuarios
-- ============================================================
IF OBJECT_ID(N'dbo.Reservas', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Reservas
    (
        Id              INT IDENTITY(1,1)  NOT NULL,
        SalaId          INT                NOT NULL,
        UsuarioId       INT                NOT NULL,
        FechaInicio     DATETIME2(0)       NOT NULL,
        FechaFin        DATETIME2(0)       NOT NULL,
        Proposito       NVARCHAR(200)      NULL,
        Estado          NVARCHAR(10)       NOT NULL CONSTRAINT DF_Reservas_Estado DEFAULT (N'Activa'),
        CreadoEn        DATETIME2(0)       NOT NULL CONSTRAINT DF_Reservas_CreadoEn DEFAULT (SYSDATETIME()),
        CanceladaEn     DATETIME2(0)       NULL,
        CONSTRAINT PK_Reservas PRIMARY KEY CLUSTERED (Id),
        CONSTRAINT FK_Reservas_Salas FOREIGN KEY (SalaId) REFERENCES dbo.Salas (Id),
        CONSTRAINT FK_Reservas_Usuarios FOREIGN KEY (UsuarioId) REFERENCES dbo.Usuarios (Id),
        CONSTRAINT CK_Reservas_Fechas CHECK (FechaFin > FechaInicio),
        CONSTRAINT CK_Reservas_Estado CHECK (Estado IN (N'Activa', N'Cancelada')),
        CONSTRAINT CK_Reservas_Cancelacion CHECK (
            (Estado = N'Cancelada' AND CanceladaEn IS NOT NULL)
            OR (Estado = N'Activa' AND CanceladaEn IS NULL)
        )
    );
END
GO
