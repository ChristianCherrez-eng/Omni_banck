Actividad 15: Ventanas de comparación y volumen acumulado

1. Consulta SQL
SELECT
    transaction_id,
    account_id,
    tx_timestamp,
    amount,

    AVG(amount) OVER (
        PARTITION BY account_id
    ) AS promedio_por_cuenta,

    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS volumen_bruto_acumulado

FROM transactions

ORDER BY account_id,
         tx_timestamp,
         transaction_id;

2. Control independiente de eventos por cuenta
SELECT
    account_id,
    COUNT(*) AS numero_eventos,
    SUM(amount) AS volumen_bruto_total
FROM transactions
GROUP BY account_id
ORDER BY account_id;

3. Control del número total de eventos
SELECT COUNT(*) AS total_eventos
FROM transactions;

Lo que aprendi: Aprendí a utilizar funciones de ventana como AVG y SUM para calcular promedios y acumulados sin perder los registros originales.

FIX:-- Una fila por evento: la media se calcula dentro de cada cuenta.
SELECT t.transaction_id,a.account_number,t.tx_timestamp,t.amount,
       ROUND(AVG(t.amount) OVER (PARTITION BY t.account_id),2) AS account_average,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id
         ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_gross_volume
FROM core.transactions t
JOIN core.accounts a ON a.account_id=t.account_id
ORDER BY a.account_number,t.tx_timestamp,t.transaction_id;

SELECT COUNT(*) AS recorded_events FROM core.transactions;
SELECT a.account_number,t.amount,t.tx_timestamp
FROM core.transactions t JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
ORDER BY t.tx_timestamp,t.transaction_id;