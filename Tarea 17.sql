Tarea 17: Extensión de Marcos de ventana y exclusion

1. Acumulados sobre las transacciones reales
SELECT
    transaction_id,
    account_id,
    tx_timestamp,
    amount,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS acumulado_rows,
    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp
        RANGE BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS acumulado_range
FROM transactions
ORDER BY account_id, tx_timestamp, transaction_id;

2. Prueba diagnóstica de ROWS y RANGE
WITH muestra(id, fecha, importe) AS (
    VALUES
        (1, DATE '2026-10-01', 10),
        (2, DATE '2026-10-01', 20),
        (3, DATE '2026-10-02', 30)
)
SELECT
    id,
    fecha,
    importe,
    SUM(importe) OVER (
        ORDER BY fecha, id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS acumulado_rows,
    SUM(importe) OVER (
        ORDER BY fecha
        RANGE BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS acumulado_range
FROM muestra
ORDER BY fecha, id;

Lo que aprendi: Aprendí las diferencias entre ROWS y RANGE, y cómo influye el orden de los registros en los resultados de las consultas

FIX:-- Entrega principal: extensión del reporte de ventanas sobre OmniBank.
SELECT account_id, transaction_id, tx_timestamp, amount,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS rows_total,
       SUM(amount) OVER (
         PARTITION BY account_id ORDER BY tx_timestamp
         RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS range_total
FROM core.transactions
ORDER BY account_id, tx_timestamp, transaction_id;

-- Control diagnóstico aislado: dos filas comparten marca temporal.
WITH sample(id, at_time, amount) AS (
 VALUES (1, TIMESTAMPTZ '2026-09-01 10:00+00',10::numeric),
        (2, TIMESTAMPTZ '2026-09-01 10:00+00',20::numeric),
        (3, TIMESTAMPTZ '2026-09-02 10:00+00',30::numeric)
)
SELECT id, amount,
 SUM(amount) OVER (ORDER BY at_time,id ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS rows_total,
 SUM(amount) OVER (ORDER BY at_time RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS range_total
FROM sample ORDER BY id;