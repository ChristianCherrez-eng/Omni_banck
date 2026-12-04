Actividad 15: Ventanas de comparación y volumen acumulado

1. Consulta SQL
SELECT
    transaction_id,
    account_id,
    tx_timestamp,
    amount,

    AVG(amount) OVER (
        PARTITION BY account_id
    ) AS promedio_por_cuenta,

    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS volumen_bruto_acumulado

FROM transactions

ORDER BY account_id,
         tx_timestamp,
         transaction_id;

2. Control independiente de eventos por cuenta
SELECT
    account_id,
    COUNT(*) AS numero_eventos,
    SUM(amount) AS volumen_bruto_total
FROM transactions
GROUP BY account_id
ORDER BY account_id;

3. Control del número total de eventos
SELECT COUNT(*) AS total_eventos
FROM transactions;