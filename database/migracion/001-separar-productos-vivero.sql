USE tiusr15pl_ProvedoresRaicesBosque;
GO

-- Provedor Vivero queda solamente para plantas.
-- Macetas, fertilizantes y herramientas se mueven al Provedor Productos.
DELETE FROM ProvedorVivero_Productos
WHERE IdProductoProvedor IN (6, 7, 8, 9);
GO

SELECT
    IdProductoProvedor,
    NombreProducto,
    Categoria,
    CantidadDisponible,
    PrecioProveedor,
    TiempoReposicionDias,
    Estado
FROM ProvedorVivero_Productos
ORDER BY IdProductoProvedor;
GO
