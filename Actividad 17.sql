Actividad 17: Marcos de ventana y exclusion

1. Consulta SQL
SELECT
    transaction_id,
    account_id,
    tx_timestamp,
    amount,

    SUM(amount) OVER (
        PARTITION BY account_id
        ORDER BY tx_timestamp, transaction_id
        ROWS BETWEEN 1 PRECEDING
        AND CURRENT ROW
    ) AS suma_dos_eventos,

    AVG(amount) OVER (
        PARTITION BY account_id
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND UNBOUNDED FOLLOWING
        EXCLUDE CURRENT ROW
    ) AS promedio_otros_eventos

FROM transactions
ORDER BY account_id, tx_timestamp, transaction_id;