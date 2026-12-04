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