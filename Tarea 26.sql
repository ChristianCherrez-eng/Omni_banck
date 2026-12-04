Tarea 26: Extensión de GIN, BRIN, GiST y refresco materializado

Parte 1. Consultar evento de auditoria
SELECT
    event_id,
    event_type,
    record_id,
    payload->>'new_balance' AS new_balance,
    recorded_at
FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED';

Parte 2. Refrescar vista materializada
REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_monthly_account_volume;

Parte 3. Consultar total materializado
SELECT
    SUM(tx_count) AS movimientos,
    SUM(total_amount) AS volumen
FROM analytics.mv_monthly_account_volume;

Parte 4. Comparar con la tabla original
SELECT
    COUNT(*) AS movimientos,
    SUM(amount) AS volumen
FROM core.transactions;

Parte 5. Examinar plan
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM audit.universal_cdc_ledger
WHERE payload ? 'new_balance';

Lo que aprendi: Aprendí a trabajar con datos JSONB y rangos de fechas, además de consultar información registrada en las auditorías.

FIX: ANALYZE audit.universal_cdc_ledger;
ANALYZE core.transactions;
SELECT event_id,record_id,recorded_at,payload->>'new_balance' AS new_balance
FROM audit.universal_cdc_ledger
WHERE event_type='BALANCE_UPDATED' AND payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT event_id FROM audit.universal_cdc_ledger WHERE payload ? 'new_balance';
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id FROM core.transactions
WHERE to_tsvector('spanish',coalesce(description,'')) @@ plainto_tsquery('spanish','Abono');
REFRESH MATERIALIZED VIEW CONCURRENTLY analytics.mv_monthly_account_volume;
SELECT (SELECT COUNT(*) FROM core.transactions) AS base_count,
       (SELECT COALESCE(SUM(tx_count),0) FROM analytics.mv_monthly_account_volume) AS materialized_count,
       (SELECT COALESCE(SUM(amount),0) FROM core.transactions) AS base_volume,
       (SELECT COALESCE(SUM(gross_volume),0) FROM analytics.mv_monthly_account_volume) AS materialized_volume;