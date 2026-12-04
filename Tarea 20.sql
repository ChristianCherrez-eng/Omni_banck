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

Lo que aprendi:  Aprendí a identificar ciclos y niveles de profundidad, además de comprobar que la estructura de datos se mantuviera correcta.

FIX: -- Entrega principal: control de la jerarquía real de OmniBank.
WITH RECURSIVE walk AS (
 SELECT unit_id,parent_unit_id,0 AS depth
 FROM core.review_units WHERE unit_id=1
 UNION ALL
 SELECT u.unit_id,u.parent_unit_id,w.depth+1
 FROM core.review_units u JOIN walk w ON u.parent_unit_id=w.unit_id
) CYCLE unit_id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows, MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM walk;

-- Control positivo aislado: una arista regresa al nodo inicial.
WITH RECURSIVE edges(parent_id,child_id) AS (
 VALUES (1,2),(2,3),(3,1),(1,4)
), walk(id,depth) AS (
 SELECT 1,0
 UNION ALL
 SELECT e.child_id,w.depth+1 FROM edges e JOIN walk w ON e.parent_id=w.id
) CYCLE id SET is_cycle USING path
SELECT COUNT(*) AS visited_rows, MAX(depth) AS max_depth,
       COUNT(*) FILTER (WHERE is_cycle) AS cycle_rows
FROM walk;