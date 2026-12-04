Actividad 22: PL/pgSQL para métricas reutilizables

1. Crear la función
CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)
RETURNS numeric
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_total numeric;
BEGIN
    SELECT COALESCE(SUM(ABS(t.amount)), 0)
    INTO v_total
    FROM core.transactions t
    JOIN accounts a ON a.account_id = t.account_id
    WHERE a.customer_id = p_customer_id;

    RETURN v_total;
END;
$$;

2. Probar la función
SELECT core.fn_customer_gross(customer_id)
FROM core.customers
WHERE first_name = 'John';

SELECT core.fn_customer_gross(customer_id)
FROM core.customers
WHERE first_name = 'Humberto';

3. Comparar con consulta directa
SELECT
    c.first_name,
    COALESCE(SUM(ABS(t.amount)), 0) AS volumen_bruto
FROM core.customers c
LEFT JOIN accounts a ON a.customer_id = c.customer_id
LEFT JOIN core.transactions t ON t.account_id = a.account_id
WHERE c.first_name IN ('John', 'Humberto')
GROUP BY c.customer_id, c.first_name;

Lo que aprendi: Aprendí a crear funciones en PostgreSQL utilizando PL/pgSQL para realizar cálculos y consultas reutilizables

FIX: CREATE OR REPLACE FUNCTION core.fn_customer_gross(p_customer_id uuid)
RETURNS numeric LANGUAGE plpgsql STABLE AS $$
DECLARE v_total numeric;
BEGIN
 SELECT COALESCE(SUM(t.amount),0) INTO v_total
 FROM core.accounts a LEFT JOIN core.transactions t USING (account_id)
 WHERE a.customer_id=p_customer_id;
 RETURN v_total;
END; $$;
SELECT core.fn_customer_gross('11111111-1111-1111-1111-111111111111');
SELECT c.email,core.fn_customer_gross(c.customer_id) AS function_volume,
       COALESCE(SUM(t.amount),0) AS direct_volume
FROM core.customers c LEFT JOIN core.accounts a USING (customer_id)
LEFT JOIN core.transactions t USING (account_id)
WHERE c.email IN ('john.doe@email.com','hlopez@email.com')
GROUP BY c.customer_id,c.email ORDER BY c.email;