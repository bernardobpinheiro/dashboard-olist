-- dim_vendedores: vendedor com cidade e estado
CREATE OR REPLACE TABLE dim_vendedores AS
SELECT
    seller_id,
    seller_city,
    seller_state
FROM read_csv('dados/olist_sellers_dataset.csv', header = true);
