# Plan - Provedor Vivero API

## Objetivo

Crear una API fake en Python con FastAPI que simule un socio comercial del vivero.

Para este proyecto, `vivero` equivale a plantas. Esta API debe consultar disponibilidad solamente para productos con `TipoProducto = 'Planta'`.

Los productos del vivero que no son plantas, como macetas, fertilizantes y herramientas, pertenecen al provedor separado `provedores/provedor-productos`.

La app movil no consumira directamente esta API.

El backend principal sera el encargado de consultar esta API del provedor. Cuando el backend principal retorne productos del vivero, incluira tambien la disponibilidad del provedor en cada producto.

## Alcance inicial

Este plan cubre solamente `provedores/provedor-vivero`.

Estado actual:

- API FastAPI creada.
- Scripts SQL creados para SQL Server.
- Integracion con el backend principal creada.
- Integracion visual creada en la app movil solamente para detalle de planta/producto.
- El provedor ahora queda limitado a plantas.

## Tecnologia

El proyecto usara:

- Python.
- FastAPI.
- Uvicorn para ejecutar la API local.
- SQL Server usando la misma configuracion de conexion que el backend principal.
- `pymssql` para conectarse a SQL Server desde Python.

La conexion a base de datos seguira la misma idea del backend actual: variables de entorno para usuario, password, servidor, base de datos y puerto.

La base de datos de los provedores sera:

```txt
tiusr15pl_ProvedoresRaicesBosque
```

Solo cambiara el nombre de las tablas usadas por cada provedor.

No usar `pyodbc` para estos provedores, porque obliga a depender de un driver ODBC instalado en Windows. Usar `pymssql` evita configurar `DB_DRIVER`.

Regla importante para consultas con parametros en `pymssql`:

```py
cursor.execute(
    "SELECT * FROM ProvedorVivero_Productos WHERE IdProductoProvedor = %s",
    (id_producto_provedor,),
)
```

No usar `?` como placeholder en consultas parametrizadas, porque ese formato es de `pyodbc` y produce error de sintaxis en SQL Server cuando se usa con `pymssql`.

## Estructura propuesta

```txt
provedores/
└── provedor-vivero/
    ├── PLAN.md
    ├── README.md
    ├── requirements.txt
    ├── app/
    │   ├── main.py
    │   ├── database.py
    │   ├── schemas.py
    │   └── routes/
    │       └── disponibilidad.routes.py
    └── database/
        ├── crear_tablas.sql
        └── datos_prueba.sql
```

## Base de datos propuesta

Usar SQL Server con la base de datos:

```txt
tiusr15pl_ProvedoresRaicesBosque
```

Cada provedor tendra sus propias tablas dentro de esa base de datos.

Regla de nombres:

```txt
Todas las tablas del provedor-vivero deben iniciar con el prefijo ProvedorVivero_
```

Tabla principal para este caso:

```txt
ProvedorVivero_Productos
```

Campos:

```txt
IdDisponibilidad     INT IDENTITY(1,1) PRIMARY KEY
IdProductoProvedor   INT NOT NULL PRIMARY KEY
NombreProducto       VARCHAR(150) NOT NULL
Categoria            VARCHAR(100) NOT NULL
CantidadDisponible   INT NOT NULL
PrecioProveedor      DECIMAL(10,2) NOT NULL
TiempoReposicionDias INT NOT NULL
Estado               VARCHAR(50) NOT NULL
FechaActualizacion   DATETIME NOT NULL DEFAULT GETDATE()
```

Notas:

- `IdProductoProvedor` sera el id propio del producto dentro del provedor.
- La tabla `Productos` del backend principal tendra `IdProductoProvedorVivero`.
- No habra foreign key entre la base principal y la base del provedor.
- La relacion sera simulada con `Productos.IdProductoProvedorVivero = ProvedorVivero_Productos.IdProductoProvedor`.
- `CantidadDisponible` sera el numero que la app mostrara en el nuevo card.
- No crear foreign keys hacia las tablas principales del backend.
- No mezclar datos del provedor con tablas como `Productos`, `Plantas` o `Categorias`.
- Si mas adelante el provedor necesita otras tablas, deben usar el mismo prefijo. Ejemplo: `ProvedorVivero_PedidosReposicion`.

Datos fake iniciales:

```txt
Monstera Deliciosa
Sansevieria
Pothos Dorado
Lavanda
Jazmin Estrella
```

## Endpoints propuestos

Base local:

```txt
http://localhost:8001
```

Endpoints:

```txt
GET /api/disponibilidad
```

Retorna todos los productos disponibles del provedor.

```json
[
  {
    "idProductoProvedor": 1,
    "nombreProducto": "Monstera Deliciosa",
    "categoria": "Plantas de Interior",
    "cantidadDisponible": 35,
    "precioProveedor": 6200,
    "tiempoReposicionDias": 3,
    "estado": "Disponible",
    "fechaActualizacion": "2026-07-26"
  }
]
```

```txt
GET /api/disponibilidad/{idProductoProvedor}
```

Retorna la disponibilidad de un producto especifico.

Respuesta exitosa:

```json
{
    "idProductoProvedor": 1,
  "nombreProducto": "Monstera Deliciosa",
  "categoria": "Plantas de Interior",
  "cantidadDisponible": 35,
  "precioProveedor": 6200,
  "tiempoReposicionDias": 3,
  "estado": "Disponible",
  "fechaActualizacion": "2026-07-26"
}
```

Respuesta si no existe:

```json
{
  "error": "Producto no encontrado en el provedor"
}
```

Codigo HTTP:

```txt
404
```

```txt
GET /api/health
```

Retorna el estado de la API.

```json
{
  "success": true,
  "message": "Provedor Vivero API funcionando correctamente"
}
```

## Integracion futura con la app movil

La app movil seguira consumiendo el backend principal:

```txt
GET /api/productos/vivero
GET /api/productos/vivero-productos
GET /api/productos/{id}
```

El backend principal consultara internamente al provedor:

```txt
GET http://localhost:8001/api/disponibilidad/{idProductoProvedor}
```

Luego el backend principal agregara esta informacion en cada producto de vivero:

```json
{
  "IdProducto": 1,
  "IdProductoProvedorVivero": 1,
  "Nombre": "Monstera Deliciosa",
  "Stock": 15,
  "Provedor": {
    "cantidadDisponible": 35,
    "tiempoReposicionDias": 3,
    "estado": "Disponible"
  }
}
```

La app usara ese campo ya incluido en la respuesta del backend principal y mostrara un card solamente en la pantalla de detalle del producto/planta.

No mostrar el card del provedor en los listados.

Pantallas donde NO debe agregarse UI del provedor:

```txt
app/src/app/(tabs)/vivero.tsx
app/src/app/(tabs)/productos.tsx
```

Pantalla donde SI debe mostrarse:

```txt
app/src/app/planta/[id].tsx
```

Texto sugerido para el card:

```txt
Disponibilidad del provedor
35 items disponibles
Reposicion en 3 dias
```

Si el provedor no tiene el producto:

```txt
Sin disponibilidad del provedor
```

Si la API del provedor falla:

```txt
No se pudo consultar el provedor
```

## Integracion futura con el backend principal

Actualizar el backend principal para que use este provedor solo cuando el producto tenga `TipoProducto = 'Planta'`.

Para productos con `TipoProducto = 'ProductoVivero'`, el backend principal debe usar `PROVEDOR_PRODUCTOS_API_URL` y `Productos.IdProductoProvedorProductos`.

El backend principal no debe asumir que `Productos.IdProducto` es igual al id del provedor. Debe usar siempre:

```txt
Productos.IdProductoProvedorVivero
```

El backend principal debera tener una variable de entorno:

```txt
PROVEDOR_VIVERO_API_URL=http://localhost:8001
```

No agregar una variable de entorno para timeout del provedor.

El timeout de consulta al provedor debe quedar fijo dentro del codigo del backend principal. Para este provedor se usara:

```txt
5000 ms
```

Esta regla se reutilizara para los siguientes provedores: configurar solo la URL base por ambiente y mantener el timeout interno.

Comportamiento esperado:

- Si el producto es planta y el provedor responde correctamente, incluir `Provedor`.
- Si `IdProductoProvedorVivero` esta vacio, incluir `Provedor: null`.
- Si el producto no existe en el provedor, incluir `Provedor: null`.
- Si la API del provedor esta apagada o falla, no romper la respuesta principal del backend; incluir `Provedor: null`.
- La app no debe conocer la URL del provedor.

## Criterios de aceptacion

La primera implementacion se considerara lista cuando:

- La API FastAPI inicie correctamente en `localhost:8001`.
- `GET /api/health` responda correctamente.
- `GET /api/disponibilidad` retorne una lista de productos fake.
- `GET /api/disponibilidad/{idProductoRaices}` retorne un producto por id.
- Si el producto no existe, retorne 404 con mensaje claro.
- La tabla `ProvedorVivero_Productos` exista en SQL Server.
- La tabla `Productos` del backend principal tenga `IdProductoProvedorVivero`.
- La tabla tenga datos seed para productos del vivero.
- El README explique como instalar, sembrar datos y ejecutar la API.
- El backend principal pueda enriquecer productos de vivero con `Provedor`.
- La app movil siga consumiendo solo el backend principal.

## Pruebas manuales esperadas

Comandos curl sugeridos:

```bash
curl http://localhost:8001/api/health
curl http://localhost:8001/api/disponibilidad
curl http://localhost:8001/api/disponibilidad/1
curl http://localhost:8001/api/disponibilidad/999
```

## Pendiente para despues

Pendiente operativo:

1. Crear la base de datos `tiusr15pl_ProvedoresRaicesBosque` en SQL Server si todavia no existe.
2. Ejecutar `database/crear_tablas.sql`.
3. Ejecutar `database/datos_prueba.sql`.
4. Crear `.env` en `provedores/provedor-vivero` con credenciales reales.
5. Levantar la API con `uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload`.
6. Configurar `PROVEDOR_VIVERO_API_URL` en el backend principal.
7. Probar `GET /api/productos/vivero` y confirmar que cada producto incluye `Provedor`.
