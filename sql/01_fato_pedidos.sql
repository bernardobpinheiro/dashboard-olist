-- fato_pedidos: uma linha por item de pedido
CREATE OR REPLACE TABLE fato_pedidos AS
WITH avaliacoes AS (
    SELECT
        order_id,
        review_score,
        ROW_NUMBER() OVER (
            PARTITION BY order_id ORDER BY review_creation_date DESC
        ) AS rn
    FROM read_csv('dados/olist_order_reviews_dataset.csv', header = true)
)
SELECT
    oi.order_id,
    o.customer_id,
    oi.product_id,
    oi.seller_id,
    CAST(o.order_purchase_timestamp AS TIMESTAMP)::DATE AS data_compra,
    oi.price,
    oi.freight_value AS frete,
    CAST(o.order_estimated_delivery_date AS TIMESTAMP)::DATE AS data_prometida,
    CAST(o.order_delivered_customer_date AS TIMESTAMP)::DATE AS data_entrega,
    o.order_status,
    DATE_DIFF(
        'day',
        CAST(o.order_estimated_delivery_date AS TIMESTAMP)::DATE,
        CAST(o.order_delivered_customer_date AS TIMESTAMP)::DATE
    ) AS dias_atraso,
    CASE
        WHEN o.order_delivered_customer_date IS NULL THEN NULL
        WHEN DATE_DIFF(
            'day',
            CAST(o.order_estimated_delivery_date AS TIMESTAMP)::DATE,
            CAST(o.order_delivered_customer_date AS TIMESTAMP)::DATE
        ) <= 0 THEN 'No prazo'
        WHEN DATE_DIFF(
            'day',
            CAST(o.order_estimated_delivery_date AS TIMESTAMP)::DATE,
            CAST(o.order_delivered_customer_date AS TIMESTAMP)::DATE
        ) <= 7 THEN '1 a 7 dias'
        ELSE '8 dias ou mais'
    END AS faixa_atraso,
    a.review_score
FROM read_csv('dados/olist_order_items_dataset.csv', header = true) oi
JOIN read_csv('dados/olist_orders_dataset.csv', header = true) o
    ON o.order_id = oi.order_id
LEFT JOIN avaliacoes a
    ON a.order_id = oi.order_id AND a.rn = 1;
