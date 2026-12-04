Tarea 15: Extensión de Ventanas de comparación y volumen acumulado

1. Consulta SQL
SELECT
    t.transaction_id,
    t.account_id,
    a.currency,
    t.tx_timestamp,
    t.amount,

    AVG(t.amount) OVER (
        PARTITION BY t.account_id
    ) AS promedio_cuenta,

    AVG(t.amount) OVER (
        PARTITION BY a.currency
    ) AS promedio_moneda,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS volumen_acumulado

FROM transactions t
JOIN accounts a
    ON t.account_id = a.account_id

ORDER BY
    t.account_id,
    t.tx_timestamp,
    t.transaction_id;

2. Control del promedio por cuenta
SELECT
    account_id,
    AVG(amount) AS promedio_cuenta
FROM transactions
WHERE account_id = 'ACCT-1001'
GROUP BY account_id;

3. Control del promedio por moneda
SELECT
    a.currency,
    AVG(t.amount) AS promedio_moneda,
    COUNT(*) AS total_eventos
FROM transactions t
JOIN accounts a
    ON t.account_id = a.account_id
WHERE a.currency = 'USD'
GROUP BY a.currency;

Lo que aprendi: Aprendí a relacionar los movimientos con las cuentas para obtener promedios por moneda y analizar mejor la información financiera.

FIX:SELECT t.transaction_id, a.account_number, a.currency, t.amount,
       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_average,
       ROUND(AVG(t.amount) OVER (PARTITION BY a.currency),2) AS currency_average,
       SUM(t.amount) OVER (PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS cumulative_gross_volume,
       ROUND(t.amount - AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_gap
FROM core.transactions t JOIN core.accounts a USING (account_id)
ORDER BY a.account_number, t.tx_timestamp, t.transaction_id;
SELECT account_id,ROUND(AVG(amount),2) AS account_average
FROM core.transactions WHERE account_id='aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa'
GROUP BY account_id;
SELECT a.currency,ROUND(AVG(t.amount),2) AS currency_average
FROM core.transactions t JOIN core.accounts a USING (account_id)
WHERE a.currency='USD' GROUP BY a.currency;