-- checagem rápida: contagem de linhas e amostra de cada tabela (critério de "pronto" da Fase 1)
SELECT 'fato_pedidos' AS tabela, COUNT(*) AS linhas FROM fato_pedidos
UNION ALL
SELECT 'dim_clientes', COUNT(*) FROM dim_clientes
UNION ALL
SELECT 'dim_produtos', COUNT(*) FROM dim_produtos
UNION ALL
SELECT 'dim_vendedores', COUNT(*) FROM dim_vendedores
UNION ALL
SELECT 'pagamentos', COUNT(*) FROM pagamentos;

SELECT * FROM fato_pedidos LIMIT 10;
