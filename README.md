# Dashboard de E-commerce — Olist (SQL + Tableau)

**Dashboard interativo:** https://public.tableau.com/app/profile/bernardo.pinheiro/viz/Olist_17969245126750/VisoGeral

Análise de cerca de 99 mil pedidos de um marketplace brasileiro (base pública da Olist, 2016–2018). Os dados foram tratados em **SQL (DuckDB)**, organizados em um **esquema estrela** e analisados em 3 painéis no **Tableau Public**: Vendas, Logística e Satisfação.

![Demonstração dos filtros](prints/demo-filtros.gif)

## Objetivo

Responder perguntas de negócio de um e-commerce e transformar os números em recomendações práticas, como faria um analista de dados ou de BI.

## Perguntas respondidas

1. **Vendas:** quanto o negócio fatura, como a receita evoluiu mês a mês e quais estados e categorias mais vendem?
2. **Logística:** quantos pedidos atrasam, o prazo prometido ao cliente é realista e onde os atrasos se concentram?
3. **Satisfação:** qual é a nota média dos clientes, o atraso derruba a nota e quais categorias são pior avaliadas?

## Principais conclusões

| Tema | O que os dados mostram | Recomendação |
|---|---|---|
| **Vendas** | R$ 13,59 mi em receita e ticket médio de R$ 137,75. A receita teve pico em nov/2017 e se estabilizou perto de R$ 1 mi/mês em 2018. SP concentra 38% da receita (R$ 5,20 mi). | Planejar estoque e logística para novembro e testar ações de crescimento fora de SP. |
| **Logística** | 6,8% dos pedidos atrasam. Em média, a entrega chega cerca de 12 dias **antes** do prometido, porque o prazo informado é quase o dobro do real. O atraso se concentra no Nordeste: AL 21,4%, MA 17,4%, SE 15,2%, PI 13,9% e CE 13,8%, contra 4,5% em SP. | Revisar transportadoras e rotas para o Nordeste e ajustar o prazo prometido por região. |
| **Satisfação** | A nota média é 4,10/5 e 14,1% dos pedidos recebem nota 1 ou 2. A nota cai com o atraso: 4,29 no prazo, 2,72 com 1 a 7 dias de atraso e 1,70 com 8 dias ou mais. As piores categorias (com pelo menos 50 pedidos) são office_furniture (3,62) e fashion_male_clothing (3,70). | Avisar o cliente assim que um atraso for detectado e investigar as avaliações das piores categorias. |

## Painéis

| Visão Geral (Vendas) | Logística | Satisfação |
|---|---|---|
| ![Visão Geral](prints/visao-geral.png) | ![Logística](prints/logistica.png) | ![Satisfação](prints/satisfacao.png) |

Todos os painéis têm filtros de data, estado e/ou categoria, que valem para todos os gráficos ao mesmo tempo. No painel de Logística, clicar em um estado filtra os KPIs e a linha do tempo.

## Modelo de dados (esquema estrela)

```mermaid
erDiagram
    fato_pedidos }o--|| dim_clientes : customer_id
    fato_pedidos }o--|| dim_produtos : product_id
    fato_pedidos }o--|| dim_vendedores : seller_id
    fato_pedidos }o--|| pagamentos : order_id
    fato_pedidos {
        string order_id
        date data_compra
        date data_prometida
        date data_entrega
        float price
        float frete
        int dias_atraso
        string faixa_atraso
        int review_score
    }
```

- **fato_pedidos:** uma linha por item de pedido, com datas, preço, frete, dias de atraso, faixa de atraso e nota da avaliação.
- **dim_clientes / dim_vendedores:** cidade e estado.
- **dim_produtos:** categoria traduzida para o inglês.
- **pagamentos:** forma de pagamento principal e número de parcelas, com uma linha por pedido.

Medidas criadas no Tableau: Receita Total, Qtd Pedidos, Ticket Médio, % Pedidos Atrasados, Atraso Médio (dias), Nota Média, % Notas Baixas (1-2), % Clientes Recorrentes e Crescimento %. Os valores foram conferidos contra consultas SQL de gabarito (`sql/08_gabarito.sql`).

## Como reproduzir

1. Baixe a base [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) no Kaggle e descompacte os CSVs em `dados/`.
2. Instale o DuckDB (`brew install duckdb`).
3. Rode `bash sql/run.sh`. O script executa, em ordem:
   - `01_fato_pedidos.sql` → `02_dim_clientes.sql` → `03_dim_produtos.sql` → `04_dim_vendedores.sql` → `05_pagamentos.sql`: criam as tabelas;
   - `06_export.sql`: exporta os CSVs tratados para `saida/`;
   - `07_checagem.sql`: confere contagens e chaves.
4. (Opcional) Rode `sql/08_gabarito.sql` para obter os valores de referência das medidas.
5. Abra `tableau/Olist.twbx` no Tableau Public Desktop, ou conecte os CSVs de `saida/` e relacione as tabelas pelas chaves acima.

## Tecnologias

SQL (DuckDB) · Tableau Public · modelagem dimensional (esquema estrela) · Git/GitHub

## Estrutura

```
sql/        scripts de preparação (DuckDB) e gabarito das medidas
tableau/    pasta de trabalho empacotada (.twbx)
prints/     capturas dos painéis e GIF de demonstração
dados/      CSVs originais do Kaggle (não versionados)
saida/      CSVs tratados para o Tableau (não versionados)
PLANO.md    plano de execução do projeto, fase a fase
```

Autor: **Bernardo Pinheiro** · [LinkedIn](https://www.linkedin.com/in/bernardopinheirof) · [GitHub](https://github.com/bernardobpinheiro)
