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

Lo que aprendi: Aprendí a trabajar con ventanas móviles utilizando ROWS y EXCLUDE CURRENT ROW para calcular valores entre diferentes movimientos.

FIX: SELECT account_id, transaction_id, amount,
       SUM(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
                         ROWS BETWEEN 1 PRECEDING AND CURRENT ROW) AS last_two_gross,
       AVG(amount) OVER (PARTITION BY account_id ORDER BY tx_timestamp, transaction_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
                         EXCLUDE CURRENT ROW) AS other_movements_average
FROM core.transactions ORDER BY account_id, tx_timestamp, transaction_id;