Tarea 20: Extensión de CYCLE y rutas seguras en grafos

1. Resumen del catálogo real
WITH RECURSIVE jerarquia(unit_id, parent_unit_id, unit_name, depth) AS (
    SELECT unit_id, parent_unit_id, unit_name, 0
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT h.unit_id, h.parent_unit_id, h.unit_name, j.depth + 1
    FROM core.review_units h
    JOIN jerarquia j
        ON h.parent_unit_id = j.unit_id
)
CYCLE unit_id SET is_cycle USING path
SELECT
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM jerarquia;

2. Resumen de la muestra cíclica
WITH RECURSIVE grafo(origen, destino) AS (
    VALUES
        (1, 2),
        (2, 3),
        (3, 1),
        (1, 4)
),
recorrido(nodo, depth) AS (
    SELECT 1, 0

    UNION ALL

    SELECT g.destino, r.depth + 1
    FROM recorrido r
    JOIN grafo g
        ON g.origen = r.nodo
)
CYCLE nodo SET is_cycle USING path
SELECT
    COUNT(*) AS visited_rows,
    MAX(depth) AS max_depth,
    COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM recorrido;