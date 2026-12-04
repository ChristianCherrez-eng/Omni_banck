Actividad 26: GIN, BRIN, GiST y refresco materializado

Parte 1. Crear ventanas de revision
CREATE TABLE IF NOT EXISTS audit.review_windows (
    window_id bigserial PRIMARY KEY,
    review_period tstzrange NOT NULL
);

INSERT INTO audit.review_windows(review_period)
SELECT tstzrange(
    '2026-09-01 00:00+00',
    '2026-10-01 00:00+00',
    '[)'
)
WHERE NOT EXISTS (
    SELECT 1 FROM audit.review_windows
);

Parte 2. Crear índices
CREATE INDEX IF NOT EXISTS idx_ledger_payload
ON audit.universal_cdc_ledger USING GIN(payload);

CREATE INDEX IF NOT EXISTS idx_ledger_text
ON core.transactions USING GIN(
    to_tsvector('spanish', description)
);

CREATE INDEX IF NOT EXISTS idx_ledger_recorded
ON audit.universal_cdc_ledger USING BRIN(recorded_at);

CREATE INDEX IF NOT EXISTS idx_review_period
ON audit.review_windows USING GIST(review_period);

Parte 3. Consultas
SELECT * FROM audit.universal_cdc_ledger
WHERE event_type = 'BALANCE_UPDATED'
AND payload @> '{"new_balance": 1}';

SELECT * FROM audit.universal_cdc_ledger
WHERE recorded_at >= CURRENT_TIMESTAMP - INTERVAL '30 days';

SELECT * FROM core.transactions
WHERE to_tsvector('spanish', description)
@@ plainto_tsquery('spanish', 'deposito');

Parte 4. Comprobar planes
EXPLAIN (ANALYZE, BUFFERS)
SELECT * FROM audit.universal_cdc_ledger
WHERE payload @> '{"new_balance": 1}';

Parte 5. Refrescar vista materializada
REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_account_month_volume;