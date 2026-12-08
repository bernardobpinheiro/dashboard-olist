-- pagamentos: forma de pagamento principal e parcelas, uma linha por pedido
-- (a tabela de pagamentos tem várias linhas por pedido; ficamos com a de maior valor)
CREATE OR REPLACE TABLE pagamentos AS
WITH principal AS (
    SELECT
        order_id,
        payment_type,
        payment_installments,
        ROW_NUMBER() OVER (
            PARTITION BY order_id ORDER BY payment_value DESC
        ) AS rn
    FROM read_csv('dados/olist_order_payments_dataset.csv', header = true)
)
SELECT
    order_id,
    payment_type AS forma_pagamento,
    payment_installments AS parcelas
FROM principal
WHERE rn = 1;
