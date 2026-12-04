Tarea 19: Extensión de Jerarquía explícita de unidades de revision

1. Consulta recursiva ascendente
WITH RECURSIVE linaje AS (
    SELECT
        unit_id,
        parent_unit_id,
        unit_name,
        0 AS profundidad
    FROM core.review_units
    WHERE unit_id = 4

    UNION ALL

    SELECT
        padre.unit_id,
        padre.parent_unit_id,
        padre.unit_name,
        hijo.profundidad + 1
    FROM core.review_units padre
    INNER JOIN linaje hijo
        ON padre.unit_id = hijo.parent_unit_id
)
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad
FROM linaje
ORDER BY profundidad;

2. Verificar el número de filas
WITH RECURSIVE linaje AS (
    SELECT unit_id, parent_unit_id, unit_name, 0 AS profundidad
    FROM core.review_units
    WHERE unit_id = 4

    UNION ALL

    SELECT p.unit_id, p.parent_unit_id, p.unit_name,
           l.profundidad + 1
    FROM core.review_units p
    JOIN linaje l ON p.unit_id = l.parent_unit_id
)
SELECT COUNT(*) AS total_filas
FROM linaje;