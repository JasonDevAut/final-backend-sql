/*
  03_ddl_sp_registrar_reserva.sql
  Stored procedure usp_RegistrarReserva: registra una reserva validando reglas
  de horario, estado de la sala y solapamientos dentro de una transacción.

  Códigos de salida (@Codigo):
    0    Reserva registrada (@ReservaId contiene su identificador)
    400  Horario inválido: orden de fechas, duración (30 min a 4 h), franja 07:00-22:00 o fechas de distinto día
    404  La sala no existe
    409  Horario ocupado por otra reserva activa de la misma sala
    422  La sala está inactiva

  Concurrencia: la sala se bloquea con UPDLOCK/ROWLOCK, lo que serializa las reservas
  de una misma sala. La consulta de solapamiento usa UPDLOCK/HOLDLOCK para bloquear el rango.
*/

USE CoworkingReservas;
GO

CREATE OR ALTER PROCEDURE dbo.usp_RegistrarReserva
    @SalaId       INT,
    @UsuarioId    INT,
    @FechaInicio  DATETIME2(0),
    @FechaFin     DATETIME2(0),
    @Proposito    NVARCHAR(200) = NULL,
    @ReservaId    INT OUTPUT,
    @Codigo       INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @ReservaId = NULL;
    SET @Codigo = 0;

    DECLARE @Activa BIT;
    DECLARE @Minutos INT = DATEDIFF(MINUTE, @FechaInicio, @FechaFin);

    -- Reglas de horario: no dependen de datos, se validan antes de abrir la transacción
    IF @FechaFin <= @FechaInicio
       OR @Minutos < 30
       OR @Minutos > 240
       OR CAST(@FechaInicio AS DATE) <> CAST(@FechaFin AS DATE)
       OR CAST(@FechaInicio AS TIME) < '07:00'
       OR CAST(@FechaFin AS TIME) > '22:00'
    BEGIN
        SET @Codigo = 400;
        RETURN;
    END

    BEGIN TRY
        BEGIN TRANSACTION;

        -- Bloquea la fila de la sala: serializa las reservas de esta sala
        SELECT @Activa = Activa
        FROM dbo.Salas WITH (UPDLOCK, ROWLOCK)
        WHERE Id = @SalaId;

        IF @Activa IS NULL
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Codigo = 404;
            RETURN;
        END

        IF @Activa = 0
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Codigo = 422;
            RETURN;
        END

        -- Control de solapamiento: bloquea el rango de reservas de la sala
        IF EXISTS (
            SELECT 1
            FROM dbo.Reservas WITH (UPDLOCK, HOLDLOCK)
            WHERE SalaId = @SalaId
              AND Estado = N'Activa'
              AND FechaInicio < @FechaFin
              AND FechaFin > @FechaInicio
        )
        BEGIN
            ROLLBACK TRANSACTION;
            SET @Codigo = 409;
            RETURN;
        END

        INSERT INTO dbo.Reservas (SalaId, UsuarioId, FechaInicio, FechaFin, Proposito, Estado)
        VALUES (@SalaId, @UsuarioId, @FechaInicio, @FechaFin, @Proposito, N'Activa');

        SET @ReservaId = SCOPE_IDENTITY();

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO
