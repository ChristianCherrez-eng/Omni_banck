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

Lo que aprendi:  Aprendí a organizar movimientos por cuenta y mes, además de utilizar funciones para comparar periodos y evitar registros duplicados.

FIX: WITH monthly AS (
 SELECT account_id, date_trunc('month',tx_timestamp)::date AS month, SUM(amount) AS gross_volume
 FROM core.transactions GROUP BY account_id, date_trunc('month',tx_timestamp)::date
), compared AS (
 SELECT *, LAG(month) OVER w AS previous_month,
           LAG(gross_volume) OVER w AS previous_volume
 FROM monthly WINDOW w AS (PARTITION BY account_id ORDER BY month)
)
SELECT account_id, month, gross_volume, previous_month, previous_volume,
       gross_volume - previous_volume AS observed_month_delta,
       (previous_month = (month - INTERVAL '1 month')::date) AS consecutive_month
FROM compared ORDER BY account_id, month;
SELECT date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS event_count,COUNT(DISTINCT account_id) AS account_month_groups
FROM core.transactions GROUP BY 1 ORDER BY 1;

