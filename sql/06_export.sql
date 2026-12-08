-- exporta as tabelas tratadas para saida/, prontas para o Tableau
COPY fato_pedidos TO 'saida/fato_pedidos.csv' (HEADER, DELIMITER ',');
COPY dim_clientes TO 'saida/dim_clientes.csv' (HEADER, DELIMITER ',');
COPY dim_produtos TO 'saida/dim_produtos.csv' (HEADER, DELIMITER ',');
COPY dim_vendedores TO 'saida/dim_vendedores.csv' (HEADER, DELIMITER ',');
COPY pagamentos TO 'saida/pagamentos.csv' (HEADER, DELIMITER ',');
