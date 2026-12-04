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