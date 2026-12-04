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

Lo que aprendi:  Aprendí a crear vistas y vistas materializadas para consultar información organizada sin tener que repetir consultas complejas.

FIX: CREATE SCHEMA IF NOT EXISTS analytics;
CREATE OR REPLACE VIEW analytics.vw_customer_activity AS
SELECT a.account_id,a.account_number,c.email,COUNT(t.transaction_id) AS tx_count,
       COALESCE(SUM(t.amount),0) AS gross_volume
FROM core.accounts a JOIN core.customers c USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
GROUP BY a.account_id,a.account_number,c.email;

CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_monthly_account_volume AS
SELECT account_id,date_trunc('month',tx_timestamp)::date AS month,
       COUNT(*) AS tx_count,SUM(amount) AS gross_volume
FROM core.transactions
GROUP BY account_id,date_trunc('month',tx_timestamp)::date
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_monthly_account_volume
ON analytics.mv_monthly_account_volume(account_id,month);
SELECT account_id,month,tx_count,gross_volume
FROM analytics.mv_monthly_account_volume ORDER BY account_id,month;