-- Gabarito da Fase 4: valores de referência pra conferir cada campo calculado no Tableau.
-- Rodar com: duckdb olist.duckdb < sql/08_gabarito.sql

SELECT 'Receita Total' AS medida, ROUND(SUM(price), 2) AS valor FROM fato_pedidos
UNION ALL
SELECT 'Qtd Pedidos', COUNT(DISTINCT order_id) FROM fato_pedidos
UNION ALL
SELECT 'Ticket Médio', ROUND(SUM(price) / COUNT(DISTINCT order_id), 2) FROM fato_pedidos
UNION ALL
SELECT '% Pedidos Atrasados',
    ROUND(100.0 * COUNT(DISTINCT CASE WHEN dias_atraso > 0 THEN order_id END)
        / COUNT(DISTINCT CASE WHEN order_status = 'delivered' THEN order_id END), 2)
FROM fato_pedidos
UNION ALL
SELECT 'Nota Média', ROUND(AVG(nota), 3)
FROM (SELECT order_id, MAX(review_score) AS nota FROM fato_pedidos GROUP BY order_id)
UNION ALL
SELECT '% Clientes Recorrentes',
    ROUND(100.0 * COUNT(CASE WHEN n_pedidos > 1 THEN 1 END) / COUNT(*), 2)
FROM (
    SELECT c.customer_unique_id, COUNT(DISTINCT f.order_id) AS n_pedidos
    FROM fato_pedidos f
    JOIN dim_clientes c ON c.customer_id = f.customer_id
    GROUP BY c.customer_unique_id
);

-- Receita por mês e crescimento % (referência pra conferir a medida "Crescimento %")
SELECT
    strftime(data_compra, '%Y-%m') AS mes,
    ROUND(SUM(price), 2) AS receita,
    ROUND(100.0 * (SUM(price) - LAG(SUM(price)) OVER (ORDER BY strftime(data_compra, '%Y-%m')))
        / LAG(SUM(price)) OVER (ORDER BY strftime(data_compra, '%Y-%m')), 2) AS crescimento_pct
FROM fato_pedidos
GROUP BY mes
ORDER BY mes;
