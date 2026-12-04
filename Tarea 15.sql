Tarea 15: Extensión de Ventanas de comparación y volumen acumulado

1. Consulta SQL
SELECT
    t.transaction_id,
    t.account_id,
    a.currency,
    t.tx_timestamp,
    t.amount,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_cuenta,

    AVG(t.amount) OVER (
        PARTITION BY a.currency
    ) AS promedio_moneda,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS volumen_acumulado

FROM transactions t
JOIN accounts a
    ON t.account_id = a.account_id

ORDER BY
    t.account_id,
    t.tx_timestamp,
    t.transaction_id;

2. Control del promedio por cuenta
SELECT
    account_id,
    AVG(amount) AS promedio_cuenta
FROM transactions
WHERE account_id = 'ACCT-1001'
GROUP BY account_id;

3. Control del promedio por moneda
SELECT
    a.currency,
    AVG(t.amount) AS promedio_moneda,
    COUNT(*) AS total_eventos
FROM transactions t
JOIN accounts a
    ON t.account_id = a.account_id
WHERE a.currency = 'USD'
GROUP BY a.currency;