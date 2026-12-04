Tarea 23: Extensión de Funciones escalares y procedimientos seguros

1. Crear el procedimiento de retiro
CREATE OR REPLACE PROCEDURE core.prc_record_withdrawal(
    p_account_id uuid,
    p_amount numeric
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF p_amount IS NULL OR p_amount <= 0 THEN
        RAISE EXCEPTION 'El importe del retiro debe ser positivo';
    END IF;

    UPDATE core.accounts
    SET balance = balance - p_amount
    WHERE account_id = p_account_id
      AND balance >= p_amount;

    IF NOT FOUND THEN
        RAISE EXCEPTION
            'Fondos insuficientes o cuenta inexistente';
    END IF;

    INSERT INTO core.transactions (
        account_id,
        amount,
        tx_type
    )
    VALUES (
        p_account_id,
        p_amount,
        'WITHDRAWAL'
    );
END;
$$;

2. Identificar la cuenta ACCT-1001
SELECT account_id, balance
FROM core.accounts
WHERE account_number = 'ACCT-1001';

3. Prueba de fondos insuficientes
SELECT
    a.balance,
    COUNT(t.transaction_id) AS movimientos
FROM core.accounts a
LEFT JOIN core.transactions t
    ON a.account_id = t.account_id
WHERE a.account_number = 'ACCT-1001'
GROUP BY a.balance;