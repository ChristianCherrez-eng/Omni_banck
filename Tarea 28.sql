Tarea 28: Extensión de Cierre analítico: flujo registrado y velocidad

Parte 1. Crear vista materializada
CREATE MATERIALIZED VIEW analytics.mv_customer_flow AS
WITH account_totals AS (
    SELECT
        customer_id,
        COUNT(*) AS account_count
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

Parte 2. Índice único
CREATE UNIQUE INDEX ux_mv_customer_flow
ON analytics.mv_customer_flow(customer_id);

Parte 3. Consultar los cuatro clients
SELECT *
FROM analytics.mv_customer_flow
ORDER BY customer_id;

Parte 4. Reconciliar clientes, cuentas y movimientos
SELECT COUNT(*) AS total_clientes
FROM core.customers;

SELECT COUNT(*) AS total_cuentas
FROM core.accounts;

SELECT
    COUNT(*) AS total_eventos,
    SUM(amount) AS volumen_bruto
FROM core.transactions;

Parte 5. Comprobar flujo de John y Humberto
SELECT first_name, account_count, event_count,
       gross_volume, net_recorded_flow
FROM analytics.mv_customer_flow
WHERE first_name IN ('John', 'Humberto')
ORDER BY first_name;

Parte 6. Refrescar la vista
REFRESH MATERIALIZED VIEW CONCURRENTLY
analytics.mv_customer_flow;

Lo que aprendi:  Aprendí a crear vistas materializadas con resúmenes por cliente, conservar clientes sin cuentas y comprobar que los totales coincidieran con las tablas originales. 

FIX: CREATE MATERIALIZED VIEW IF NOT EXISTS analytics.mv_customer_flow AS
WITH account_counts AS (
 SELECT customer_id,COUNT(DISTINCT account_id) AS account_count FROM core.accounts GROUP BY customer_id
), customer_flow AS (
 SELECT a.customer_id,COALESCE(SUM(t.amount),0) AS gross_volume,
        COALESCE(SUM(core.fn_signed_amount(t.tx_type,t.amount)),0) AS net_recorded_flow
 FROM core.accounts a LEFT JOIN core.transactions t USING (account_id)
 GROUP BY a.customer_id
)
SELECT c.customer_id,c.email,COALESCE(ac.account_count,0) AS account_count,
       COALESCE(cf.gross_volume,0) AS gross_volume,
       COALESCE(cf.net_recorded_flow,0) AS net_recorded_flow
FROM core.customers c LEFT JOIN account_counts ac USING (customer_id)
LEFT JOIN customer_flow cf USING (customer_id)
WITH DATA;
CREATE UNIQUE INDEX IF NOT EXISTS uq_mv_customer_flow
ON analytics.mv_customer_flow(customer_id);
SELECT email,account_count,gross_volume,net_recorded_flow
FROM analytics.mv_customer_flow ORDER BY email;