Tarea 22: Extensión de PL/pgSQL para métricas reutilizables

1. Crear la función
CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_count bigint;
BEGIN
    SELECT COUNT(*)
    INTO v_count
    FROM core.transactions
    WHERE account_id = p_account_id;

    RETURN v_count;
END;
$$;

2. Probar las funciones
SELECT core.fn_account_tx_count(account_id)
FROM accounts
WHERE account_id IN ('ACCT-3002', 'ACCT-1001');

3. Comparar con COUNT directo
SELECT account_id, COUNT(*) AS total_movimientos
FROM core.transactions
WHERE account_id IN ('ACCT-3002', 'ACCT-1001')
GROUP BY account_id;

Lo que aprendi: Aprendí a contar los movimientos de una cuenta mediante funciones y controlar los resultados cuando no existen registros.

FIX:CREATE OR REPLACE FUNCTION core.fn_account_tx_count(p_account_id uuid)
RETURNS bigint LANGUAGE plpgsql STABLE AS $$
DECLARE v_count bigint;
BEGIN
 SELECT COUNT(*) INTO v_count FROM core.transactions WHERE account_id=p_account_id;
 RETURN v_count;
END; $$;
SELECT core.fn_account_tx_count('dddddddd-dddd-dddd-dddd-dddddddddddd');
SELECT a.account_number,core.fn_account_tx_count(a.account_id) AS function_count,
       (SELECT COUNT(*) FROM core.transactions t WHERE t.account_id=a.account_id) AS direct_count
FROM core.accounts a WHERE a.account_number IN ('ACCT-3002','ACCT-1001')
ORDER BY a.account_number;