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