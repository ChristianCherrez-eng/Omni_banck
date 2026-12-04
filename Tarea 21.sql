Tarea 21: Extensión de Vistas y materialización de movimientos

1. Verificar y refrescar
SELECT ispopulated
FROM pg_matviews
WHERE matviewname = 'mv_monthly_account_volume';

SELECT indexname
FROM pg_indexes
WHERE indexname = 'ux_monthly_account_volume';

REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

2. Comparar materializada y tabla original
SELECT
    month,
    SUM(tx_count) AS movimientos,
    SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume
GROUP BY month
ORDER BY month;

SELECT
    DATE_TRUNC('month', tx_timestamp) AS month,
    COUNT(*) AS movimientos,
    SUM(ABS(amount)) AS volumen
FROM core.transactions
GROUP BY DATE_TRUNC('month', tx_timestamp)
ORDER BY month;

3. Verificar cuentas
SELECT COUNT(*) AS total_cuentas
FROM analytics.vw_customer_activity;