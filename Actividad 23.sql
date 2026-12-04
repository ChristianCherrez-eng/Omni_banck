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

Lo que aprendi:Aprendí a crear funciones que calc ulan movimientos positivos y negativos, además de procedimientos para registrar depósitos de forma segura.

FIX: CREATE OR REPLACE FUNCTION core.fn_signed_amount(p_type core.tipo_transaccion,p_amount numeric)
RETURNS numeric LANGUAGE sql IMMUTABLE STRICT AS $$
 SELECT CASE WHEN p_type='DEPOSIT' THEN p_amount ELSE -p_amount END;
$$;
CREATE OR REPLACE PROCEDURE core.prc_record_deposit(p_account_id uuid,p_amount numeric)
LANGUAGE plpgsql AS $$
BEGIN
 IF p_amount IS NULL OR p_amount<=0 THEN RAISE EXCEPTION 'amount must be positive'; END IF;
 UPDATE core.accounts SET balance=balance+p_amount,updated_at=CURRENT_TIMESTAMP
 WHERE account_id=p_account_id AND is_active;
 IF NOT FOUND THEN RAISE EXCEPTION 'active account not found'; END IF;
 INSERT INTO core.transactions(account_id,tx_type,amount,description)
 VALUES(p_account_id,'DEPOSIT',p_amount,'Depósito registrado por procedimiento');
END; $$;
SELECT core.fn_signed_amount('DEPOSIT'::core.tipo_transaccion,25) AS deposit_flow,
       core.fn_signed_amount('WITHDRAWAL'::core.tipo_transaccion,25) AS withdrawal_flow;
SELECT balance AS before_balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS before_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
BEGIN;
CALL core.prc_record_deposit('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',25);
SELECT balance AS trial_balance FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS trial_events FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';
ROLLBACK;
SELECT balance AS after_rollback FROM core.accounts WHERE account_number='ACCT-1001';
SELECT COUNT(*) AS events_after_rollback FROM core.transactions
WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa';