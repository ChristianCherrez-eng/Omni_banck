Actividad 28: Cierre analítico: flujo registrado y velocidad

Parte 1. Vista de flujo por evento
CREATE SCHEMA IF NOT EXISTS analytics;

CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT
    t.transaction_id,
    t.account_id,
    t.tx_type,
    t.amount,
    t.tx_timestamp,

    core.fn_signed_amount(t.tx_type, t.amount)
        AS net_recorded_flow,

    SUM(t.amount) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp, t.transaction_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS gross_volume,

    COUNT(*) OVER (
        PARTITION BY t.account_id
        ORDER BY t.tx_timestamp
        RANGE BETWEEN INTERVAL '72 hours' PRECEDING
                  AND CURRENT ROW
    ) AS events_last_72h

FROM core.transactions t;

Parte 2. Resumen por cliente
CREATE OR REPLACE VIEW analytics.vw_customer_recorded_summary AS
WITH account_totals AS (
    SELECT customer_id, COUNT(*) AS account_count
    FROM core.accounts
    GROUP BY customer_id
),
flow_totals AS (
    SELECT
        a.customer_id,
        COUNT(v.transaction_id) AS event_count,
        COALESCE(SUM(v.amount), 0) AS gross_volume,
        COALESCE(SUM(v.net_recorded_flow), 0)
            AS net_recorded_flow
    FROM core.accounts a
    LEFT JOIN analytics.vw_account_recorded_flow v
        ON v.account_id = a.account_id
    GROUP BY a.customer_id
)
SELECT
    c.customer_id,
    c.first_name,
    COALESCE(at.account_count, 0) AS account_count,
    COALESCE(ft.event_count, 0) AS event_count,
    COALESCE(ft.gross_volume, 0) AS gross_volume,
    COALESCE(ft.net_recorded_flow, 0)
        AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_totals at
    ON at.customer_id = c.customer_id
LEFT JOIN flow_totals ft
    ON ft.customer_id = c.customer_id;

Parte 3. Comprobar el flujo de John
SELECT *
FROM analytics.vw_customer_recorded_summary
WHERE first_name = 'John';

Parte 4. Comprobar a Humberto
SELECT *
FROM analytics.vw_customer_recorded_summary
WHERE first_name = 'Humberto';

Parte 5. Ventana de 72 horas
SELECT
    transaction_id,
    tx_timestamp,
    events_last_72h
FROM analytics.vw_account_recorded_flow
WHERE account_id IN (
    SELECT account_id
    FROM core.accounts
    WHERE customer_id = '11111111-1111-1111-1111-111111111111'
)
ORDER BY tx_timestamp, transaction_id;

Parte 6. Ejemplo aislado de deduplicación
WITH deliveries(logical_key, receipt_id, received_at) AS (
    VALUES
        ('EVT-01', 1, TIMESTAMP '2026-09-03 10:00'),
        ('EVT-01', 2, TIMESTAMP '2026-09-03 10:05'),
        ('EVT-02', 3, TIMESTAMP '2026-09-03 11:00')
),
ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            PARTITION BY logical_key
            ORDER BY received_at, receipt_id
        ) AS rn
    FROM deliveries
)
SELECT logical_key, receipt_id, received_at
FROM ranked
WHERE rn = 1;

Parte 7. Control directo
SELECT
    COUNT(*) AS event_count,
    SUM(amount) AS gross_volume,
    SUM(core.fn_signed_amount(tx_type, amount))
        AS net_recorded_flow
FROM core.transactions
WHERE account_id IN (
    SELECT account_id
    FROM core.accounts
    WHERE customer_id = '11111111-1111-1111-1111-111111111111'
);

lo que aprendi:  Aprendí a crear consultas analíticas para calcular flujos financieros, movimientos acumulados y actividad reciente de las cuentas.

FIX: CREATE OR REPLACE VIEW analytics.vw_account_recorded_flow AS
SELECT t.transaction_id,t.account_id,t.tx_timestamp,t.tx_type,t.amount,
       core.fn_signed_amount(t.tx_type,t.amount) AS signed_flow,
       SUM(t.amount) OVER (
         PARTITION BY t.account_id ORDER BY t.tx_timestamp,t.transaction_id
         ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
       ) AS cumulative_gross_volume,
       COUNT(*) OVER (
         PARTITION BY t.account_id ORDER BY t.tx_timestamp
         RANGE BETWEEN INTERVAL '72 hours' PRECEDING AND CURRENT ROW
       ) AS events_72h
FROM core.transactions t;

SELECT a.account_number,v.transaction_id,v.events_72h
FROM analytics.vw_account_recorded_flow v
JOIN core.accounts a USING(account_id)
WHERE a.account_number='ACCT-1001'
  AND v.tx_timestamp=TIMESTAMPTZ '2026-09-03 10:00+00';

-- Las cuentas distintas se preagregan; DISTINCT no se usa dentro de OVER.
WITH account_counts AS (
 SELECT customer_id,COUNT(DISTINCT account_id) AS account_count
 FROM core.accounts GROUP BY customer_id
), customer_flow AS (
 SELECT a.customer_id,COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING(account_id)
 GROUP BY a.customer_id
)
SELECT c.email,COALESCE(ac.account_count,0) AS account_count,
       COALESCE(cf.gross_volume,0) AS gross_volume,
       COALESCE(cf.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c
LEFT JOIN account_counts ac USING(customer_id)
LEFT JOIN customer_flow cf USING(customer_id)
ORDER BY c.email;

-- Duplicados lógicos solo en staging de ejemplo; la fuente está en FROM.
WITH staging(event_key,delivery_id,received_at) AS (
 VALUES ('E1',1,TIMESTAMPTZ '2026-09-01 10:00+00'),
        ('E1',2,TIMESTAMPTZ '2026-09-01 10:01+00'),
        ('E2',3,TIMESTAMPTZ '2026-09-02 10:00+00')
), ranked AS (
 SELECT event_key,delivery_id,
        ROW_NUMBER() OVER (
          PARTITION BY event_key ORDER BY received_at DESC,delivery_id DESC
        ) AS rn
 FROM staging
)
SELECT event_key,delivery_id FROM ranked WHERE rn=1 ORDER BY event_key;
