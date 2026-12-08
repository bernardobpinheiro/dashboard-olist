-- dim_produtos: produto com categoria traduzida para inglês (sem categoria quando faltar)
CREATE OR REPLACE TABLE dim_produtos AS
SELECT
    p.product_id,
    COALESCE(t.product_category_name_english, 'sem categoria') AS categoria
FROM read_csv('dados/olist_products_dataset.csv', header = true) p
LEFT JOIN read_csv('dados/product_category_name_translation.csv', header = true) t
    ON t.product_category_name = p.product_category_name;
