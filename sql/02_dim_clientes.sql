-- dim_clientes: um cliente por linha (customer_id), com customer_unique_id para medir recompra
CREATE OR REPLACE TABLE dim_clientes AS
SELECT
    customer_id,
    customer_unique_id,
    customer_city,
    customer_state
FROM read_csv('dados/olist_customers_dataset.csv', header = true);
