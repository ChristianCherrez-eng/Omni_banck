Actividad 23: Funciones escalares y procedimientos seguros

1. Función de flujo con signo
CREATE OR REPLACE FUNCTION core.fn_signed_amount(
    p_type core.tipo_transaccion,
    p_amount numeric
)
RETURNS numeric
LANGUAGE sql
IMMUTABLE STRICT
AS $$
    SELECT CASE
        WHEN p_type = 'DEPOSIT' THEN p_amount
        ELSE -p_amount
    END;
$$;

SELECT
    core.fn_signed_amount('DEPOSIT', 25),
    core.fn_signed_amount('WITHDRAWAL', 5);

2. Procedimiento de depósito
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe debe ser positivo';
    END IF;

    UPDATE core.accounts
    SET balance = balance + p_amount
    WHERE account_id = p_account_id
      AND status = 'ACTIVE';

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Cuenta inexistente o inactiva';
    END IF;

    INSERT INTO core.transactions(account_id, amount, tx_type)
    VALUES (p_account_id, p_amount, 'DEPOSIT');
END;
$$;

3. Prueba reversible
BEGIN;

CALL core.prc_record_deposit(
    'UUID_DE_ACCT-1001', 25
);

SELECT account_id, balance
FROM core.accounts
WHERE account_id = 'UUID_DE_ACCT-1001';

SELECT COUNT(*), SUM(amount)
FROM core.transactions
WHERE account_id = 'UUID_DE_ACCT-1001'
  AND tx_type = 'DEPOSIT';

ROLLBACK;