Actividad 24: Auditoría CDC de cambios de balance

1. Crear el esquema y el ledger
CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS audit.universal_cdc_ledger (
    event_id bigserial PRIMARY KEY,
    source_table text NOT NULL,
    event_type text NOT NULL,
    record_id uuid NOT NULL,
    payload jsonb NOT NULL,
    recorded_at timestamptz NOT NULL DEFAULT CURRENT_TIMESTAMP
);

2. Crear la función de auditoria
CREATE OR REPLACE FUNCTION audit.fn_balance_cdc()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    IF OLD.balance IS DISTINCT FROM NEW.balance THEN

        INSERT INTO audit.universal_cdc_ledger (
            source_table,
            event_type,
            record_id,
            payload
        )
        VALUES (
            'core.accounts',
            'BALANCE_UPDATED',
            NEW.account_id,
            jsonb_build_object(
                'old_balance', OLD.balance,
                'new_balance', NEW.balance
            )
        );

    END IF;

    RETURN NEW;
END;
$$;

3. Crear el trigger
DROP TRIGGER IF EXISTS trg_balance_cdc
ON core.accounts;

CREATE TRIGGER trg_balance_cdc
AFTER UPDATE ON core.accounts
FOR EACH ROW
WHEN (OLD.balance IS DISTINCT FROM NEW.balance)
EXECUTE FUNCTION audit.fn_balance_cdc();

4. Comprobar el estado inicial de ACCT-3001
SELECT account_id, balance
FROM core.accounts
WHERE account_number = 'ACCT-3001';