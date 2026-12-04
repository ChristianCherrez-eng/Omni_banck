Actividad 20: CYCLE y rutas seguras en grafos

1. Revisar el catálogo real
WITH RECURSIVE jerarquia AS (
    SELECT
        unit_id,
        parent_unit_id,
        unit_name,
        0 AS profundidad
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT
        h.unit_id,
        h.parent_unit_id,
        h.unit_name,
        j.profundidad + 1
    FROM core.review_units h
    JOIN jerarquia j
        ON h.parent_unit_id = j.unit_id
)
CYCLE unit_id SET es_ciclo USING ruta
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad,
    es_ciclo,
    ruta
FROM jerarquia
ORDER BY profundidad, unit_id;

2. Verificar los resultados reales
WITH RECURSIVE jerarquia AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 AS profundidad
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT h.unit_id, h.parent_unit_id, h.unit_name,
           j.profundidad + 1
    FROM core.review_units h
    JOIN jerarquia j ON h.parent_unit_id = j.unit_id
)
CYCLE unit_id SET es_ciclo USING ruta
SELECT
    COUNT(*) AS unidades_alcanzadas,
    COUNT(*) FILTER (WHERE es_ciclo) AS ciclos_detectados,
    MAX(profundidad) AS profundidad_maxima
FROM jerarquia;

3. Demostrar CYCLE con aristas aisladas
WITH RECURSIVE grafo(origen, destino) AS (
    VALUES
        (1, 2),
        (2, 3),
        (3, 1),
        (1, 4)
),
recorrido(nodo) AS (
    SELECT 1

    UNION ALL

    SELECT g.destino
    FROM recorrido r
    JOIN grafo g ON g.origen = r.nodo
)
CYCLE nodo SET es_ciclo USING ruta
SELECT nodo, es_ciclo, ruta
FROM recorrido;
