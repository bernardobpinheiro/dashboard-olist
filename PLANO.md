# Plano de Implementação: Dashboard Olist (Tableau Public, 100% Mac)

Adaptado em 8/12/2026. Plano original pensado para Power BI (que exige Windows); como o projeto vai todo no Mac, a ferramenta de BI passa a ser o **Tableau Public** — gratuito, nativo de Mac, e os conceitos (relacionamentos, esquema estrela, campos calculados) são praticamente os mesmos do Power BI. Bônus: o Tableau Public publica o dashboard com link público direto, então a Fase 7 fica mais simples (não depende só de prints/gif).

## Resumo e cronograma

Mesmo cronograma do plano original: ~5 semanas, de 7/12 a 10/1, 1 a 2h por dia. A semana da prova do Cambridge (18/12) continua leve de propósito. Agora **todas** as fases rodam no Mac — nenhuma depende de Windows/VM.

Cada fase termina com um critério de "pronto quando". Só passe para a próxima depois de cumpri-lo.

## Fase 0: Ambiente — ✅ feito

- [x] Pasta `dashboard-olist` com `dados/`, `sql/`, `saida/`, `prints/`
- [x] `git init` + `.gitignore` (ignora `dados/` e `saida/`)
- [x] Repositório no GitHub (privado por enquanto: `bernardobpinheiro/dashboard-olist`) + primeiro commit
- [x] DuckDB instalado (`brew install duckdb`)
- [x] Baixar a base "Brazilian E-Commerce Public Dataset by Olist" no Kaggle e descompactar em `dados/` (manual, pelo site)
- [x] Baixar e instalar o Tableau Public Desktop (tableau.com/products/public/download) — nativo de Mac
- [ ] Criar conta gratuita no Tableau Public (necessária para publicar depois)

**Pronto quando:** os CSVs estão em `dados/`, o DuckDB abre e o Tableau Public Desktop abriu pelo menos uma vez.

## Fase 1: Preparação dos dados em SQL — igual ao plano original

Sem mudanças: todo o trabalho é em SQL no DuckDB.

| Arquivo SQL | Tabela gerada | O que faz |
| --- | --- | --- |
| `01_fato_pedidos.sql` | `fato_pedidos` | Uma linha por item de pedido: pedido, cliente, produto, vendedor, data da compra, preço, frete, data prometida, data de entrega, dias de atraso e nota da avaliação |
| `02_dim_clientes.sql` | `dim_clientes` | Cliente com cidade e estado (`customer_unique_id` para recompra) |
| `03_dim_produtos.sql` | `dim_produtos` | Produto com categoria traduzida |
| `04_dim_vendedores.sql` | `dim_vendedores` | Vendedor com cidade e estado |
| `05_pagamentos.sql` | `pagamentos` | Forma de pagamento principal e parcelas, resumidas 1 linha por pedido |
| `06_export.sql` | arquivos em `saida/` | `COPY ... TO 'saida/<tabela>.csv' (HEADER)` |

Cuidados: filtrar `order_status = 'delivered'` para atraso; ficar com a avaliação mais recente por pedido; produtos sem categoria → "sem categoria". A faixa de atraso (no prazo / 1-7 dias / 8+ dias) pode já virar uma coluna aqui, em SQL — mais simples do que recriar depois no Tableau.

- [x] Rodar `sql/run.sh` (executa os 6 scripts em sequência)
- [x] Conferir contagens e amostra (`sql/07_checagem.sql`): fato_pedidos 112.650 · dim_clientes 99.441 · dim_produtos 32.951 · dim_vendedores 3.095 · pagamentos 99.440
- [x] CSVs tratados exportados em `saida/`

**Pronto quando:** cada tabela conferida com `COUNT(*)` e `SELECT ... LIMIT 10`, CSVs em `saida/`.

## Fase 2: Primeiros passos no Tableau Public (semana 2, leve)

Semana da prova do Cambridge (18/12) — ~30 min/dia.

- [ ] Trilha gratuita do Tableau (tableau.com/learn/training, free training videos), focando em **relacionamentos entre tabelas** e **campos calculados**
- [x] Conectar só `fato_pedidos.csv` e `dim_clientes.csv` (Conectar a dados → Arquivo de texto)
- [x] Ligar as duas pelo `customer_id` na tela de relacionamentos
- [x] Criar o campo calculado `Receita Total = SUM([price])`
- [x] Fazer um gráfico de barras de receita por estado e usar um filtro de ano
- [ ] (opcional) Segunda planilha + dashboard com ação de filtro, pra ver o destaque passar entre gráficos
- [x] Descartar o exercício (não publicar). O arquivo de verdade começa do zero na Fase 3.

**Pronto quando:** você explica com suas palavras o que é um relacionamento e por que o campo calculado muda quando você filtra.

## Fase 3: Modelo em esquema estrela (semana 3)

Mesma ideia do plano original: 1 fato + 4 dimensões, ligadas sempre de dimensão (um) para fato (muitos).

- [x] Conectar os 5 CSVs de `saida/` (fato_pedidos, dim_clientes, dim_produtos, dim_vendedores, pagamentos)
- [x] Conferir tipos de dados na aba de conexão: datas como Data, valores como Número (decimal)
- [x] Criar os relacionamentos na tela de modelo (não usar "Join" nem "Blend" — usar **Relationships**, que é o equivalente do esquema estrela do Power BI e evita duplicar linhas)
- [x] O Tableau já gera uma hierarquia de datas automática a partir de qualquer campo de data — não é preciso recriar uma `dim_datas` manual
- [ ] Esconder os campos de chave (ids) na planilha, deixando visíveis só os campos de análise

**Pronto quando:** a tela de relacionamentos mostra a mesma estrela do desenho original (1 fato, 4 dimensões), todas ligadas por relationship (não join físico).

## Fase 4: Campos calculados (semana 3)

Equivalente às medidas DAX do plano original — mesma lógica, sintaxe do Tableau. Organizar numa pasta de campos chamada "Medidas" dentro do painel de dados.

| Medida | Fórmula no Tableau | Responde à pergunta |
| --- | --- | --- |
| Receita Total | `SUM([price])` | Vendas |
| Qtd Pedidos | `COUNTD([order_id])` | Vendas |
| Ticket Médio | `IFNULL(SUM([price]) / COUNTD([order_id]), 0)` | Vendas |
| Crescimento % | Quick Table Calculation "Percent Difference" sobre Receita Total, calculado ao longo do mês | Vendas |
| % Pedidos Atrasados | `COUNTD(IF [dias_atraso] > 0 THEN [order_id] END) / COUNTD(IF [order_status]='delivered' THEN [order_id] END)` | Logística |
| Nota Média | `AVG({FIXED [order_id] : MAX([review_score])})` (LOD fixa por pedido, evita contar a nota 1x por item) | Satisfação |
| % Clientes Recorrentes | `COUNTD(IF {FIXED [customer_unique_id]: COUNTD([order_id])} > 1 THEN [customer_unique_id] END) / COUNTD([customer_unique_id])` | Clientes |

A LOD (`{FIXED ...}`) na Nota Média existe pelo mesmo motivo do `AVERAGEX` no plano original: a fato tem 1 linha por item, então um pedido com 3 itens contaria a nota 3x sem a correção.

Gabarito pra conferir (calculado em `sql/08_gabarito.sql`, com os CSVs atuais):

| Medida | Valor de referência |
| --- | --- |
| Receita Total | R$ 13.591.643,70 |
| Qtd Pedidos | 98.666 |
| Ticket Médio | R$ 137,75 |
| % Pedidos Atrasados | 6,77% |
| Nota Média | 4,105 |
| % Clientes Recorrentes | 3,05% |

Crescimento % não tem um único número de referência (é mês a mês), mas o script também gera a receita e o crescimento mês a mês pra comparar pelo menos um ponto — repare que set/2016 e set/2018 têm pouquíssimos pedidos (começo/fim da base), então o crescimento desses meses é sempre fora da curva; não é erro seu.

- [x] Receita Total
- [x] Qtd Pedidos
- [x] Ticket Médio
- [x] Crescimento %
- [x] % Pedidos Atrasados
- [x] Nota Média
- [x] % Clientes Recorrentes
- [x] Conferir cada campo contra o gabarito acima

**Pronto quando:** cada campo calculado foi conferido contra o mesmo número calculado em SQL no DuckDB.

## Fase 5: As 3 dashboards (semana 4)

Mesmas 3 páginas do plano original, agora como "Dashboards" do Tableau (cada um reunindo algumas "Sheets"/planilhas).

| Dashboard | Topo (BANs/cartões de texto) | Gráficos | Filtros |
| --- | --- | --- | --- |
| Visão geral | Receita Total, Qtd Pedidos, Ticket Médio, Crescimento % | Linha de receita por mês, barras por estado, top 10 categorias | Data, estado, categoria |
| Logística | % Pedidos Atrasados, atraso médio em dias | Prazo prometido x real por mês, % de atraso por estado | Data, estado |
| Satisfação | Nota Média, % de notas 1 e 2 | Nota média por faixa de atraso, categorias com pior nota | Data, categoria |

Dicas:
- Mesmo layout e paleta nas 3 dashboards, com o título da pergunta no topo.
- Usar "Actions" (ações de filtro) entre as planilhas de um mesmo dashboard, equivalente ao cross-filter automático do Power BI.
- Mapas do Tableau são geralmente melhores que os do Power BI para o Brasil, mas manter o plano B de barras por estado se o geocoding de alguma cidade falhar.

- [ ] Dashboard "Visão geral"
- [ ] Dashboard "Logística"
- [ ] Dashboard "Satisfação"
- [ ] Mesmo layout/paleta nos 3 e ações de filtro entre as planilhas de cada um

**Pronto quando:** os 3 dashboards respondem às perguntas sem explicação, e os filtros/ações funcionam em todos os gráficos.

## Fase 6: Conclusões e recomendações (semana 4) — igual ao plano original

Três conclusões, cada uma com: (1) o que os dados mostram, com número; (2) por que importa para o negócio; (3) o que fazer. Candidatas: atraso x nota, estados com mais atraso, categorias que mais faturam.

- [ ] Conclusão 1 (Vendas)
- [ ] Conclusão 2 (Logística)
- [ ] Conclusão 3 (Satisfação)

**Pronto quando:** as 3 conclusões cabem em uma página e cada número pode ser apontado num gráfico.

## Fase 7: Publicação, GitHub e currículo (semana 5) — quase pronta (falta repositório público + currículo)

- [x] Publicar o workbook no Tableau Public (Servidor → Salvar no Tableau Public) — gera um link público navegável sem precisar instalar nada
- [x] Salvar o `.twbx` (pacote do workbook) no repositório também, como backup
- [x] Prints das 3 dashboards em `prints/`
- [x] GIF ou vídeo curto (30-60s) clicando nos filtros
- [x] Esquema estrela documentado no README (diagrama Mermaid; print da tela de relacionamentos opcional)
- [x] README com: objetivo, perguntas, como reproduzir (link do Kaggle + ordem dos SQLs), link do dashboard no Tableau Public, prints e as 3 conclusões
- [x] Revisar o README como se fosse o recrutador: em 1 minuto dá pra entender o projeto e já clicar no link vivo do dashboard?
- [ ] Adicionar ao currículo e LinkedIn (com o link do Tableau Public, que é clicável e interativo — vantagem sobre um `.pbix`)
- [ ] Decidir se o repositório fica público nesse ponto (hoje está privado) e fixar no perfil do GitHub

**Pronto quando:** o link do dashboard no Tableau Public e o link do repositório podem ser mandados numa candidatura sem explicação extra.

## Riscos e como contornar

| Risco | Como contornar |
| --- | --- |
| Campo calculado dá número estranho | Conferir a direção dos relacionamentos (dimensão → fato) e comparar com o mesmo cálculo em SQL |
| LOD (`{FIXED}`) confunde no início | É o ponto mais diferente do Power BI; praticar primeiro com a Nota Média antes de generalizar |
| A prova do Cambridge e as festas tomam tempo | A semana 2 já é leve. Se atrasar, simplificar os visuais, mas nunca cortar as conclusões |
| Querer deixar tudo perfeito antes de publicar | Publicar a primeira versão na semana 5 (mesmo privado no Tableau Public) e melhorar depois |
| Dados sensíveis publicados sem querer | A base da Olist é pública e anonimizada — ok publicar no Tableau Public sem restrição |
