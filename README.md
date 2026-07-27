# Provedor Vivero API

API fake en Python con FastAPI para simular la disponibilidad de plantas de un socio comercial del vivero.

Este provedor cubre solamente productos con `TipoProducto = 'Planta'`.
Los productos del vivero que no son plantas se manejan en `provedores/provedor-productos`.

## Instalacion

```bash
python -m venv .venv
.venv\Scripts\activate
pip install -r requirements.txt
```

Copiar `.env.example` a `.env` y completar las credenciales reales de SQL Server.

Esta API usa `pymssql`, por lo que no necesita configurar `DB_DRIVER` ni instalar un driver ODBC en Windows.

## Base de datos

La base de datos usada por los provedores es:

```txt
tiusr15pl_ProvedoresRaicesBosque
```

Ejecutar primero:

```txt
database/crear_tablas.sql
database/datos_prueba.sql
```

## Ejecutar

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8001 --reload
```

## Render

Para deploy en Render, este proyecto fija Python con:

```txt
runtime.txt
python-3.12.8
```

Esto evita problemas de instalacion de `pymssql` cuando Render intenta usar una version de Python sin wheel compatible.

## Pruebas

```bash
curl http://localhost:8001/api/health
curl http://localhost:8001/api/disponibilidad
curl http://localhost:8001/api/disponibilidad/1
curl http://localhost:8001/api/disponibilidad/999
```
