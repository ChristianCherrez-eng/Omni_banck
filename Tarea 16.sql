Tarea 16: Extensión de Ranking, cuantiles y LAG

1. Consulta SQL
WITH mensual AS (
    SELECT
        account_id,
        DATE_TRUNC('month', tx_timestamp) AS mes,
        SUM(amount) AS volumen_mensual
    FROM transactions
    GROUP BY
        account_id,
        DATE_TRUNC('month', tx_timestamp)
)
SELECT
    account_id,
    mes,
    volumen_mensual,
    LAG(mes) OVER (
        PARTITION BY account_id
        ORDER BY mes
    ) AS mes_anterior,
    LAG(volumen_mensual) OVER (
        PARTITION BY account_id
        ORDER BY mes
    ) AS volumen_anterior
FROM mensual
ORDER BY account_id, mes;

2. Control de grupos mensuales
SELECT
    DATE_TRUNC('month', tx_timestamp) AS mes,
    COUNT(*) AS eventos
FROM transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY mes;

