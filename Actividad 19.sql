Actividad 19: Jerarquía explícita de unidades de revision

1. Crear la tabla y cargar los datos
CREATE TABLE IF NOT EXISTS core.review_units (
  unit_id integer PRIMARY KEY,
  parent_unit_id integer REFERENCES core.review_units(unit_id),
  unit_name text NOT NULL
);

INSERT INTO core.review_units(unit_id, parent_unit_id, unit_name)
VALUES
  (1, NULL, 'Central'),
  (2, 1, 'Revisión norte'),
  (3, 1, 'Revisión sur'),
  (4, 2, 'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;

2. Consulta recursiva descendente
WITH RECURSIVE jerarquia AS (
    SELECT
        unit_id,
        parent_unit_id,
        unit_name,
        0 AS profundidad,
        ARRAY[unit_id] AS ruta
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT
        hijo.unit_id,
        hijo.parent_unit_id,
        hijo.unit_name,
        padre.profundidad + 1,
        padre.ruta || hijo.unit_id
    FROM core.review_units hijo
    INNER JOIN jerarquia padre
        ON hijo.parent_unit_id = padre.unit_id
)
SELECT
    unit_id,
    unit_name,
    parent_unit_id,
    profundidad,
    ruta
FROM jerarquia
ORDER BY profundidad, unit_id;

3. Verificar las unidades y el linaje
WITH RECURSIVE jerarquia AS (
    SELECT unit_id, parent_unit_id, unit_name,
           0 AS profundidad, ARRAY[unit_id] AS ruta
    FROM core.review_units
    WHERE parent_unit_id IS NULL

    UNION ALL

    SELECT h.unit_id, h.parent_unit_id, h.unit_name,
           j.profundidad + 1, j.ruta || h.unit_id
    FROM core.review_units h
    JOIN jerarquia j ON h.parent_unit_id = j.unit_id
)
SELECT
    COUNT(*) AS unidades_alcanzadas,
    COUNT(*) FILTER (WHERE unit_id = 4) AS equipo_encontrado
FROM jerarquia;

Lo que aprendi:  Aprendí a utilizar consultas recursivas para recorrer estructuras jerárquicas y relacionar registros mediante sus identificadores.

FIX: CREATE TABLE IF NOT EXISTS core.review_units (
 unit_id integer PRIMARY KEY,
 parent_unit_id integer REFERENCES core.review_units(unit_id),
 unit_name text NOT NULL
);
INSERT INTO core.review_units(unit_id,parent_unit_id,unit_name) VALUES
 (1,NULL,'Central'),(2,1,'Revisión norte'),(3,1,'Revisión sur'),(4,2,'Equipo de cuentas')
ON CONFLICT (unit_id) DO NOTHING;
WITH RECURSIVE tree AS (
 SELECT unit_id,parent_unit_id,unit_name,0 AS depth,ARRAY[unit_id] AS path
 FROM core.review_units WHERE parent_unit_id IS NULL
 UNION ALL
 SELECT child.unit_id,child.parent_unit_id,child.unit_name,tree.depth+1,tree.path||child.unit_id
 FROM core.review_units child JOIN tree ON child.parent_unit_id=tree.unit_id
 WHERE tree.depth < 10
)
SELECT unit_id,parent_unit_id,unit_name,depth,path FROM tree ORDER BY path;