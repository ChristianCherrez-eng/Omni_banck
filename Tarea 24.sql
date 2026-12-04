
Tarea 24: Extensión de Auditoría CDC y guardia del ledger
Parte 1. Crear función de guardia
CREATE OR REPLACE FUNCTION audit.fn_prevent_transaction_changes()
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
    RAISE EXCEPTION
        'Historial inmutable: no se permite UPDATE ni DELETE de movimientos';

    RETURN OLD;
END;
$$;

Parte 2. Crear trigger de protección
DROP TRIGGER IF EXISTS trg_immutable_transactions
ON core.transactions;

CREATE TRIGGER trg_immutable_transactions
BEFORE UPDATE OR DELETE ON core.transactions
FOR EACH ROW
EXECUTE FUNCTION audit.fn_prevent_transaction_changes();

Parte 3. Consultar movimiento original
SELECT transaction_id, amount, tx_type, account_id
FROM core.transactions
WHERE transaction_id =
'10000000-0000-0000-0000-000000000001';

Parte 4. Intentar modificar el movimiento
DO $$
BEGIN
    BEGIN
        UPDATE core.transactions
        SET amount = 200
        WHERE transaction_id =
        '10000000-0000-0000-0000-000000000001';

    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'UPDATE rechazado: %', SQLERRM;
    END;
END;
$$;

Parte 5. Comprobar que sigue intacto
SELECT transaction_id, amount, tx_type, account_id
FROM core.transactions
WHERE transaction_id =
'10000000-0000-0000-0000-000000000001';