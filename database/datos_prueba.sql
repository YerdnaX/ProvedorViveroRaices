USE tiusr15pl_ProvedoresRaicesBosque;
GO

MERGE ProvedorVivero_Productos AS destino
USING (
    VALUES
        (1, 'Monstera Deliciosa', 'Plantas de Interior', 35, 6200.00, 3, 'Disponible'),
        (2, 'Sansevieria', 'Plantas de Interior', 48, 4800.00, 2, 'Disponible'),
        (3, 'Pothos Dorado', 'Plantas de Interior', 60, 3300.00, 2, 'Disponible'),
        (4, 'Lavanda', 'Plantas de Exterior', 22, 2600.00, 5, 'Disponible'),
        (5, 'Jazmin Estrella', 'Plantas de Exterior', 15, 3900.00, 6, 'Disponible')
) AS origen (
    IdProductoProvedor,
    NombreProducto,
    Categoria,
    CantidadDisponible,
    PrecioProveedor,
    TiempoReposicionDias,
    Estado
)
ON destino.IdProductoProvedor = origen.IdProductoProvedor
WHEN MATCHED THEN
    UPDATE SET
        NombreProducto = origen.NombreProducto,
        Categoria = origen.Categoria,
        CantidadDisponible = origen.CantidadDisponible,
        PrecioProveedor = origen.PrecioProveedor,
        TiempoReposicionDias = origen.TiempoReposicionDias,
        Estado = origen.Estado,
        FechaActualizacion = GETDATE()
WHEN NOT MATCHED THEN
    INSERT (
        IdProductoProvedor,
        NombreProducto,
        Categoria,
        CantidadDisponible,
        PrecioProveedor,
        TiempoReposicionDias,
        Estado
    )
    VALUES (
        origen.IdProductoProvedor,
        origen.NombreProducto,
        origen.Categoria,
        origen.CantidadDisponible,
        origen.PrecioProveedor,
        origen.TiempoReposicionDias,
        origen.Estado
    );
GO
