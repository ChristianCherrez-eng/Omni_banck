Tarea 27: Extensión de RBAC y seguridad por fila en cuentas

Parte 1. Política UPDATE
GRANT UPDATE ON core.accounts TO omnibank_app;

CREATE POLICY accounts_update_policy
ON core.accounts
FOR UPDATE
TO omnibank_app
USING (
    customer_id =
    NULLIF(current_setting('omnibank.customer_id', true), '')::uuid
    AND is_active = true
)
WITH CHECK (
    customer_id =
    NULLIF(current_setting('omnibank.customer_id', true), '')::uuid
    AND is_active = true
);

Parte 2. Prueba reversible como John
BEGIN;
SET LOCAL ROLE omnibank_app;

SELECT set_config(
    'omnibank.customer_id',
    '11111111-1111-1111-1111-111111111111',
    true
);

-- John ve sus dos cuentas
SELECT account_number, balance
FROM core.accounts;

-- Actualiza su cuenta: debe afectar 1 fila
UPDATE core.accounts
SET balance = balance + 1
WHERE account_number = 'ACCT-1001';

-- Comprueba el cambio dentro de la transacción
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

-- Cuenta de Jane: debe afectar 0 filas
UPDATE core.accounts
SET balance = balance + 1
WHERE account_number = 'ACCT-2001';

-- Jane no debe ser visible
SELECT account_number
FROM core.accounts
WHERE account_number = 'ACCT-2001';

ROLLBACK;

Parte 3. Verificación administrative
SELECT account_number, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

Parte 4. Lectura sin context
BEGIN;
SET LOCAL ROLE omnibank_app;

SELECT COUNT(*) AS cuentas_visibles
FROM core.accounts;

ROLLBACK;