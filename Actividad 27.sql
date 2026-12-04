Actividad 27: RBAC y seguridad por fila en cuentas

Parte 1. Crear rol y permisos
CREATE ROLE omnibank_app NOLOGIN;

GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;

Parte 2. Activar seguridad RLS
ALTER TABLE core.accounts
ENABLE ROW LEVEL SECURITY;

CREATE POLICY accounts_select_policy
ON core.accounts
FOR SELECT
TO omnibank_app
USING (
    customer_id =
    NULLIF(
        current_setting('omnibank.customer_id', true),
        ''
    )::uuid
);

Parte 3. Probar sin context
BEGIN;

SET LOCAL ROLE omnibank_app;

SELECT COUNT(*)
FROM core.accounts;

ROLLBACK;

Parte 4. Probar con John
BEGIN;

SET LOCAL ROLE omnibank_app;

SELECT set_config(
    'omnibank.customer_id',
    '11111111-1111-1111-1111-111111111111',
    true
);

SELECT account_number, customer_id
FROM core.accounts;

ROLLBACK;

Lo que aprendi:Aprendí a implementar seguridad por roles y políticas RLS para controlar qué información puede consultar cada usuario.

FIX: DO $$ BEGIN
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='omnibank_app') THEN
   CREATE ROLE omnibank_app NOLOGIN NOBYPASSRLS;
 END IF;
END $$;
GRANT USAGE ON SCHEMA core TO omnibank_app;
GRANT SELECT ON core.accounts TO omnibank_app;
ALTER TABLE core.accounts ENABLE ROW LEVEL SECURITY;
CREATE POLICY account_owner_select ON core.accounts FOR SELECT TO omnibank_app
USING (customer_id=NULLIF(current_setting('omnibank.customer_id',true),'')::uuid);
BEGIN;
SET LOCAL ROLE omnibank_app;
SELECT COUNT(*) AS without_context FROM core.accounts;
SELECT set_config('omnibank.customer_id','11111111-1111-1111-1111-111111111111',true);
SELECT account_number,customer_id FROM core.accounts ORDER BY account_number;
ROLLBACK;