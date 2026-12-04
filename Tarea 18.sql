Tarea 18: Extensión de Agregaciones OLAP sobre dimensiones reales

1. Consulta con CUBE
SELECT
    currency,
    account_type,
    SUM(balance) AS saldo_total,
    GROUPING(currency) AS grupo_moneda,
    GROUPING(account_type) AS grupo_tipo
FROM accounts
WHERE status = 'ACTIVE'
GROUP BY CUBE(currency, account_type);

2. Control del saldo total
SELECT SUM(balance) AS saldo_total
FROM accounts
WHERE status = 'ACTIVE';