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

Lo que aprendi:Aprendí a utilizar ROLLUP y GROUPING SETS para generar agrupaciones y resúmenes de información financiera.

FIX: SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END AS currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level, SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY ROLLUP(currency,account_type) ORDER BY GROUPING(currency,account_type),currency,account_type;

SELECT CASE WHEN GROUPING(currency)=1 THEN 'TODAS' ELSE currency::text END AS currency,
       CASE WHEN GROUPING(account_type)=1 THEN 'TODOS' ELSE account_type::text END AS account_type,
       GROUPING(currency,account_type) AS subtotal_level,SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY GROUPING SETS ((currency,account_type),(currency),())
ORDER BY GROUPING(currency,account_type),currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;