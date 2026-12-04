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

Lo que aprendi:  Aprendí a restringir las actualizaciones para que cada usuario solamente pueda modificar sus propias cuentas, protegiendo la información de los demás.

FIX: GRANT UPDATE (balance,updated_at) ON core.accounts TO omnibank_app;
CREATE POLICY account_owner_update ON core.accounts FOR UPDATE TO omnibank_app
USING (customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND is_active)
WITH CHECK (customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid AND is_active);

-- Prueba aislada del comportamiento esperado.
BEGIN;
SET LOCAL ROLE omnibank_app;
DO $$
DECLARE n integer;
BEGIN
 SELECT COUNT(*) INTO n FROM core.accounts;
 ASSERT n=0, 'RLS without context';
 PERFORM set_config('omnibank.customer_id','11111111-1111-1111-1111-111111111111',true);
 SELECT COUNT(*) INTO n FROM core.accounts;
 ASSERT n=2, 'RLS own accounts';
 UPDATE core.accounts SET balance=balance+1 WHERE account_number='ACCT-1001';
 GET DIAGNOSTICS n=ROW_COUNT;
 ASSERT n=1, 'owner UPDATE';
 UPDATE core.accounts SET balance=balance+1 WHERE account_number='ACCT-2001';
 GET DIAGNOSTICS n=ROW_COUNT;
 ASSERT n=0, 'foreign UPDATE';
END $$;
ROLLBACK;
SELECT account_number,balance FROM core.accounts WHERE account_number='ACCT-1001';
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS without_context_again FROM core.accounts;
ROLLBACK;