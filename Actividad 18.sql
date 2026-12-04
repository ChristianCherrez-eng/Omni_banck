Actividad 18: Agregaciones OLAP sobre dimensiones reales

1. Control del saldo total
SELECT SUM(balance) AS saldo_total
FROM accounts
WHERE status = 'ACTIVE';

2. Consulta con ROLLUP
SELECT
    currency,
    account_type,
    SUM(balance) AS saldo_total,
    GROUPING(currency, account_type) AS nivel
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY ROLLUP(currency, account_type)
ORDER BY currency, account_type;

3. Consulta con GROUPING SETS
SELECT
    currency,
    account_type,
    SUM(balance) AS saldo_total,
    GROUPING(currency, account_type) AS nivel
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY GROUPING SETS (
    (currency, account_type),
    (currency),
    ()
)
ORDER BY currency, account_type;