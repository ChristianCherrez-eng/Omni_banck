Actividad 25: Planes de ejecución e índices B-tree

Parte 1. Consultar version
SELECT version();

Parte 2. Consulta de movimientos
SELECT *
FROM core.transactions
WHERE account_id = (
    SELECT account_id FROM core.accounts
    WHERE account_number = 'ACCT-1001'
)
AND tx_timestamp >= '2026-09-01';

Parte 3. Plan inicial
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.transactions
WHERE account_id = (
    SELECT account_id FROM core.accounts
    WHERE account_number = 'ACCT-1001'
)
AND tx_timestamp >= '2026-09-01';

Parte 4. Consulta de cuentas activas
SELECT *
FROM core.accounts
WHERE customer_id = (
    SELECT customer_id FROM core.customers
    WHERE first_name = 'John'
    LIMIT 1
)
AND is_active = true;

Parte 5. Crear índices
CREATE INDEX idx_transactions_account_timestamp
ON core.transactions (account_id, tx_timestamp DESC);

CREATE INDEX idx_accounts_active_customer
ON core.accounts (customer_id)
WHERE is_active = true;

Parte 6. Actualizar estadísticas
ANALYZE core.transactions;
ANALYZE core.accounts;

Lo que aprendi:  Aprendí a utilizar índices para mejorar el rendimiento de las consultas y analizar su funcionamiento mediante EXPLAIN ANALYZE.

Lo que aprendi: SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
CREATE INDEX IF NOT EXISTS idx_tx_account_time
ON core.transactions(account_id,tx_timestamp DESC) INCLUDE (amount,tx_type);
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
ANALYZE core.transactions;
ANALYZE core.accounts;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount,tx_type,tx_timestamp FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
  AND tx_timestamp>=TIMESTAMPTZ '2026-09-01 00:00+00'
ORDER BY tx_timestamp DESC;
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;