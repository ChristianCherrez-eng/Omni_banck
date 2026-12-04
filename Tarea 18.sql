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

Lo que aprendi: Aprendí a utilizar CUBE para obtener diferentes combinaciones de agrupaciones y comprobar los totales de los datos.

FIX: SELECT GROUPING(currency,account_type) AS subtotal_level,
       currency, account_type, COUNT(*) AS account_count, SUM(balance) AS balance_total
FROM core.accounts WHERE is_active
GROUP BY CUBE(currency,account_type)
ORDER BY subtotal_level,currency,account_type;
SELECT SUM(balance) AS direct_total FROM core.accounts WHERE is_active;