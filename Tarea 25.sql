Tarea 25: Extensión de Planes de ejecución e índices B-tree

Parte 1. Crear índice de retiros
CREATE INDEX idx_withdrawals
ON core.transactions (amount)
WHERE tx_type = 'WITHDRAWAL' AND amount >= 50;

Parte 2. Consultar retiros de John
SELECT *
FROM core.transactions
WHERE tx_type = 'WITHDRAWAL'
AND amount >= 50
AND account_id IN (
    SELECT a.account_id
    FROM core.accounts a
    JOIN core.customers c ON a.customer_id = c.customer_id
    WHERE c.first_name = 'John'
);

Parte 3. Crear índice de cuentas activas
CREATE INDEX idx_active_accounts
ON core.accounts (account_number)
WHERE is_active = true;

Parte 4. Consultar ACCT-1001
SELECT *
FROM core.accounts
WHERE account_number = 'ACCT-1001'
AND is_active = true;

Parte 5. Examinar planes
EXPLAIN (ANALYZE, BUFFERS)
SELECT *
FROM core.transactions
WHERE tx_type = 'WITHDRAWAL'
AND amount >= 50;

Lo que aprendi:  Aprendí a implementar índices parciales y comprobar cómo ayudan a encontrar información de manera más eficiente.

FIX:CREATE INDEX IF NOT EXISTS idx_tx_withdrawal_50
ON core.transactions(account_id,tx_timestamp DESC)
WHERE tx_type='WITHDRAWAL' AND amount>=50;
CREATE INDEX IF NOT EXISTS idx_accounts_active_customer
ON core.accounts(customer_id) WHERE is_active;
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;
EXPLAIN (ANALYZE, BUFFERS)
SELECT transaction_id,amount FROM core.transactions
WHERE tx_type='WITHDRAWAL' AND amount>=50
  AND account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
EXPLAIN (ANALYZE, BUFFERS)
SELECT account_number FROM core.accounts
WHERE customer_id='11111111-1111-1111-1111-111111111111' AND is_active;