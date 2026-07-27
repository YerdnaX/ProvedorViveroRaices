# Guia de integracion con Render

Esta guia explica como publicar `Provedor Vivero API` en Render como un Web Service.

Este provedor cubre solamente plantas (`TipoProducto = 'Planta'`). Los productos del vivero que no son plantas se publican en `provedor-productos`.

## Requisitos

- Tener el repo del provedor subido a GitHub.
- Tener una cuenta en Render.
- Tener acceso a la base de datos SQL Server `tiusr15pl_ProvedoresRaicesBosque`.
- Haber ejecutado los scripts:

```txt
database/crear_tablas.sql
database/datos_prueba.sql
```

## Configuracion en Render

Crear un nuevo servicio:

```txt
New
Web Service
Build and deploy from a Git repository
```

Seleccionar el repo:

```txt
git@github.com:YerdnaX/ProvedorViveroRaices.git
```

Configurar:

```txt
Name: provedor-vivero-raices
Environment: Python
Branch: master
Root Directory: dejar vacio
Build Command: pip install -r requirements.txt
Start Command: uvicorn app.main:app --host 0.0.0.0 --port $PORT
```

Render asigna el puerto mediante la variable `PORT`, por eso el start command debe usar `$PORT`.

El repo incluye `runtime.txt` y `.python-version` con:

```txt
python-3.12.8
```

Esto es importante porque `pymssql` puede fallar en Render si intenta compilarse desde codigo fuente con una version de Python sin wheel compatible.

## Variables de entorno

Agregar estas variables en Render:

```txt
DB_USER=usuario_sql
DB_PASSWORD=password_sql
DB_SERVER=tiusr15pl.cuc-carrera-ti.ac.cr
DB_DATABASE=tiusr15pl_ProvedoresRaicesBosque
DB_PORT=1433
PYTHON_VERSION=3.12.8
```

No agregar:

```txt
DB_DRIVER
DB_ENCRYPT
DB_TRUST_CERT
```

Esta API usa `pymssql`, no `pyodbc`.

## Endpoints para probar

Cuando Render termine el deploy, probar:

```txt
GET https://provedor-vivero-raices.onrender.com/api/health
GET https://provedor-vivero-raices.onrender.com/api/disponibilidad
GET https://provedor-vivero-raices.onrender.com/api/disponibilidad/1
```

Ejemplos con curl:

```bash
curl https://provedor-vivero-raices.onrender.com/api/health
curl https://provedor-vivero-raices.onrender.com/api/disponibilidad
curl https://provedor-vivero-raices.onrender.com/api/disponibilidad/1
```

## Integracion con el backend principal

Cuando la API del provedor este publicada, actualizar el backend principal con:

```txt
PROVEDOR_VIVERO_API_URL=https://provedor-vivero-raices.onrender.com
```

No agregar una variable de timeout. El timeout queda fijo en el codigo del backend principal.

El backend principal seguira respondiendo:

```json
{
  "IdProducto": 1,
  "IdProductoProvedorVivero": 1,
  "Nombre": "Monstera Deliciosa",
  "Provedor": {
    "cantidadDisponible": 35,
    "tiempoReposicionDias": 3,
    "estado": "Disponible"
  }
}
```

## Errores comunes

Si Render muestra error de conexion a SQL Server:

- Revisar que `DB_SERVER`, `DB_DATABASE`, `DB_USER`, `DB_PASSWORD` y `DB_PORT` esten correctos.
- Confirmar que el servidor SQL acepte conexiones externas desde Render.
- Confirmar que la base `tiusr15pl_ProvedoresRaicesBosque` existe.
- Confirmar que la tabla `ProvedorVivero_Productos` existe y tiene datos.

Si aparece un error relacionado con ODBC:

- Revisar que `requirements.txt` use `pymssql`.
- Revisar que el codigo importe `pymssql`.
- No usar `pyodbc`.
- No agregar `DB_DRIVER`.

Si aparece un error instalando `pymssql` relacionado con `setuptools_scm`:

- Confirmar que existe `runtime.txt`.
- Confirmar que contiene `python-3.12.8`.
- Hacer un nuevo deploy limpio en Render.
- No cambiar a Python 3.13 para este provedor.

Si aparece error de sintaxis cerca de `?`:

- Cambiar los parametros SQL a `%s`.
- `pymssql` no usa `?` como placeholder.
