# CineGest 2.0 — Consultas SQL (DML)

Sistema de gestión de una cadena de cines implementado en Oracle. Este repositorio contiene el esquema relacional, los datos de prueba y todas las consultas DML desarrolladas sobre la base de datos.

---

## Esquema relacional

```
CINES        (id_cine, nombre, ciudad)
PELICULAS    (id_pelicula, titulo, director, genero)
PROYECCIONES (id_proyeccion, id_cine*, id_pelicula*, fecha, hora, recaudacion)
                                  FK↑           FK↑
```

---

## Archivos SQL

| Archivo | Descripción |
|---|---|
| `create_tables.sql` | Creación de las tres tablas con sus claves primarias y foráneas |
| `insert_data.sql` | Inserción de los datos de prueba (3 cines, 4 películas, 5 proyecciones) |

Ejecutar en orden en SQL Developer o sqlplus antes de lanzar las consultas.

---

## Consultas desarrolladas

### 1. Consultas básicas y composiciones

#### 1.1 Películas de Ciencia Ficción ordenadas alfabéticamente

```sql
SELECT titulo, genero
FROM PELICULAS
WHERE genero = 'Ciencia Ficcion'
ORDER BY titulo ASC;
```

#### 1.2 Nombre del cine y título de película con INNER JOIN

Composición interna entre las tres tablas para ver cada proyección realizada:

```sql
SELECT c.nombre AS nombre_cine,
       p.titulo AS titulo_pelicula
FROM CINES c
INNER JOIN PROYECCIONES pr ON c.id_cine    = pr.id_cine
INNER JOIN PELICULAS    p  ON pr.id_pelicula = p.id_pelicula
ORDER BY c.nombre, p.titulo;
```

#### 1.3 Cines que NO han proyectado películas (composición externa)

LEFT OUTER JOIN para mostrar todos los cines, incluyendo los que no tienen proyecciones (`id_pelicula` aparecerá como NULL):

```sql
SELECT c.nombre        AS nombre_cine,
       pr.id_pelicula  AS id_pelicula
FROM CINES c
LEFT OUTER JOIN PROYECCIONES pr ON c.id_cine = pr.id_cine
ORDER BY c.nombre;
```

---

### 2. Consultas de resumen y agrupación

#### 2.1 Recaudación total acumulada por cine

```sql
SELECT c.nombre            AS nombre_cine,
       SUM(pr.recaudacion) AS recaudacion_total
FROM CINES c
INNER JOIN PROYECCIONES pr ON c.id_cine = pr.id_cine
GROUP BY c.nombre
ORDER BY recaudacion_total DESC;
```

#### 2.2 Solo cines con recaudación total > 5.000 €

```sql
SELECT c.nombre            AS nombre_cine,
       SUM(pr.recaudacion) AS recaudacion_total
FROM CINES c
INNER JOIN PROYECCIONES pr ON c.id_cine = pr.id_cine
GROUP BY c.nombre
HAVING SUM(pr.recaudacion) > 5000
ORDER BY recaudacion_total DESC;
```

> **¿Por qué `HAVING` y no `WHERE`?**  
> `WHERE` filtra filas individuales **antes** del `GROUP BY`, por lo que no puede referenciar funciones de agregación como `SUM`. Usar `WHERE SUM(...)` lanzaría el error ORA-00934.  
> `HAVING` actúa **después** del `GROUP BY`, filtrando sobre el resultado ya agrupado.

---

### 3. Subconsultas

#### 3.1 Películas con recaudación por sesión superior a la media

Subconsulta anidada de tres niveles: calcula la media global, obtiene los `id_pelicula` con al menos una sesión por encima y recupera los títulos:

```sql
SELECT DISTINCT p.titulo
FROM PELICULAS p
WHERE p.id_pelicula IN (
    SELECT pr.id_pelicula
    FROM PROYECCIONES pr
    WHERE pr.recaudacion > (
        SELECT AVG(recaudacion)
        FROM PROYECCIONES
    )
)
ORDER BY p.titulo;
```

#### 3.2 Comparativa de herramientas: GUI vs CLI

El comando DML que impulsa la visualización en ambas herramientas es `SELECT`.

| | SQL Developer / GUI | sqlplus (CLI) |
|---|---|---|
| **Resultados** | Cuadrícula visual interactiva | Texto plano en terminal |
| **Funcionalidades extra** | Ordenar, filtrar, exportar, plan de consulta | Scripting, automatización |
| **Datos devueltos** | Idénticos | Idénticos |

Las diferencias son únicamente de presentación y ergonomía.

---

### 4. Optimización de consultas

#### 4.1 Índice para búsquedas por fecha

```sql
CREATE INDEX idx_proyecciones_fecha
ON PROYECCIONES (fecha);
```

Sin índice el motor realiza un **Full Table Scan** recorriendo todos los bloques. Con el índice B-tree, ejecuta un **Index Range Scan** en O(log n), accediendo únicamente a los bloques relevantes.

#### 4.2 Versión ineficiente vs versión optimizada

**Versión ineficiente:**

```sql
-- Problemas:
-- 1) TO_CHAR sobre columna indexada inhabilita el uso del índice.
-- 2) SELECT * transfiere todas las columnas (tráfico de red innecesario).
-- 3) Sintaxis de JOIN implícita (coma), menos legible.

SELECT *
FROM PROYECCIONES pr, PELICULAS p
WHERE pr.id_pelicula = p.id_pelicula
  AND TO_CHAR(pr.fecha, 'YYYY') = '2023';
```

**Versión optimizada:**

```sql
-- Mejoras:
-- 1) Rango de fechas puro: Oracle puede usar idx_proyecciones_fecha.
-- 2) SELECT solo la columna necesaria: menor tráfico de red.
-- 3) INNER JOIN explícito: más legible y estándar SQL:1999.

SELECT DISTINCT p.titulo
FROM PELICULAS p
INNER JOIN PROYECCIONES pr ON p.id_pelicula = pr.id_pelicula
WHERE pr.fecha >= DATE '2023-01-01'
  AND pr.fecha <  DATE '2024-01-01';
```

| Aspecto | V1 (ineficiente) | V2 (optimizada) |
|---|---|---|
| **Tráfico de red** | `SELECT *` devuelve todas las columnas | Solo transfiere `titulo` |
| **Uso de memoria** | Full Scan puede requerir sort/hash | El índice reduce filas antes de operar en memoria |
| **Índice** | `TO_CHAR()` sobre la columna → Full Table Scan | Rango de fechas directo → Index Range Scan |

---

## Requisitos

- Oracle Database (probado con Oracle XE)
- SQL Developer o sqlplus
