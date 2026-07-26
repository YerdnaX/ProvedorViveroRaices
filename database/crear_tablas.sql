USE master;
GO

IF DB_ID('tiusr15pl_ProvedoresRaicesBosque') IS NULL
BEGIN
    CREATE DATABASE tiusr15pl_ProvedoresRaicesBosque;
END;
GO

USE tiusr15pl_ProvedoresRaicesBosque;
GO

IF OBJECT_ID('ProvedorVivero_Productos', 'U') IS NULL
BEGIN
    CREATE TABLE ProvedorVivero_Productos (
        IdProductoProvedor   INT NOT NULL PRIMARY KEY,
        NombreProducto       VARCHAR(150) NOT NULL,
        Categoria            VARCHAR(100) NOT NULL,
        CantidadDisponible   INT NOT NULL,
        PrecioProveedor      DECIMAL(10,2) NOT NULL,
        TiempoReposicionDias INT NOT NULL,
        Estado               VARCHAR(50) NOT NULL,
        FechaActualizacion   DATETIME NOT NULL DEFAULT GETDATE()
    );
END;
GO

IF COL_LENGTH('ProvedorVivero_Productos', 'IdProductoProvedor') IS NULL
BEGIN
    ALTER TABLE ProvedorVivero_Productos
    ADD IdProductoProvedor INT NULL;
END;
GO

IF COL_LENGTH('ProvedorVivero_Productos', 'IdProductoRaices') IS NOT NULL
BEGIN
    ALTER TABLE ProvedorVivero_Productos
    ALTER COLUMN IdProductoRaices INT NULL;
END;
GO

IF EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UQ_ProvedorVivero_Productos_IdProductoRaices'
      AND object_id = OBJECT_ID('ProvedorVivero_Productos')
)
BEGIN
    DROP INDEX UQ_ProvedorVivero_Productos_IdProductoRaices
    ON ProvedorVivero_Productos;
END;
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE name = 'UQ_ProvedorVivero_Productos_IdProductoProvedor'
      AND object_id = OBJECT_ID('ProvedorVivero_Productos')
)
BEGIN
    CREATE UNIQUE INDEX UQ_ProvedorVivero_Productos_IdProductoProvedor
    ON ProvedorVivero_Productos(IdProductoProvedor)
    WHERE IdProductoProvedor IS NOT NULL;
END;
GO
