Actividad 21: Vistas y materialización de movimientos

1. Crear el esquema y la vista normal
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT
    a.account_id,
    a.currency,
    a.account_type,
    COUNT(t.transaction_id) AS tx_count,
    COALESCE(SUM(ABS(t.amount)), 0) AS gross_volume
FROM accounts a
LEFT JOIN core.transactions t
    ON a.account_id = t.account_id
GROUP BY a.account_id, a.currency, a.account_type;

2. Crear la vista materializada
CREATE MATERIALIZED VIEW analytics.mv_monthly_account_volume AS
SELECT
    account_id,
    DATE_TRUNC('month', tx_timestamp) AS month,
    COUNT(*) AS tx_count,
    SUM(ABS(amount)) AS gross_volume
FROM core.transactions
GROUP BY account_id, DATE_TRUNC('month', tx_timestamp);

3. Crear índice y refrescar
CREATE UNIQUE INDEX ux_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id, month);

REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

4. Verificar resultados
SELECT COUNT(*) FROM analytics.vw_customer_activity;

SELECT
    COUNT(*) AS grupos,
    SUM(tx_count) AS movimientos,
    SUM(gross_volume) AS volumen
FROM analytics.mv_monthly_account_volume;