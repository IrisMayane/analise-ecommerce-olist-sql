# Análise de e-commerce brasileiro com SQL

Projeto de análise de dados com **SQL** sobre quase **100 mil pedidos reais** de um e-commerce brasileiro (Olist, 2016 a 2018).

A ideia é responder perguntas de negócio que qualquer loja online precisa entender: como as vendas evoluem, quais categorias mais faturam, onde a entrega atrasa, se o atraso derruba a nota do cliente e se os clientes voltam a comprar.

**Ferramentas:** SQL (SQLite) · Python (só para carregar os dados e gerar os gráficos)
**Técnicas de SQL usadas:** `JOIN`, `GROUP BY` / `HAVING`, CTEs (`WITH`), `CASE WHEN`, funções de janela (`LAG`, `RANK`, `NTILE`, `SUM() OVER`), cálculo com datas.

---

## Principais descobertas

### 1. Atraso na entrega derruba a nota do cliente
Esse é o achado mais forte do projeto. Pedidos entregues no prazo têm nota média **4,29**. Com mais de uma semana de atraso, a nota cai para menos de **1,8**, e **8 em cada 10** clientes dão nota 1 ou 2.

![Nota média por atraso](imagens/atraso_vs_nota.png)

| Situação da entrega | Pedidos | Nota média | % de notas 1 ou 2 |
|---|---:|---:|---:|
| No prazo ou antes | 89.443 | 4,29 | 9,2% |
| Atraso de 1 a 3 dias | 1.852 | 3,29 | 32,2% |
| Atraso de 4 a 7 dias | 1.748 | 2,11 | 67,6% |
| Atraso de 8 a 14 dias | 1.446 | 1,67 | 80,1% |
| Atraso de mais de 14 dias | 1.335 | 1,73 | 78,2% |

➡️ **O que fazer:** cumprir o prazo vale mais para a satisfação do cliente do que quase qualquer outra ação. Até 1 a 3 dias de atraso já tiram 1 ponto da nota.

### 2. O atraso se concentra no Nordeste e no Rio de Janeiro
No geral, **6,8%** dos pedidos chegam atrasados. Em Alagoas, são **21,4%**, ou 1 em cada 5. Já São Paulo, que tem 42% dos pedidos, fica em **4,5%**.

![Atraso por estado](imagens/atraso_por_estado.png)

➡️ **O que fazer:** rever as transportadoras e as promessas de prazo para AL, MA, SE, PI, CE, BA e RJ.

### 3. O frete pesa muito mais fora do Sudeste
Em SP, o frete equivale a **13,9%** do valor dos produtos. Na maioria dos estados do Norte e Nordeste, fica entre **20% e 28%**: chega a **26%** no Maranhão e a **28%** em Roraima. Isso ajuda a explicar por que essas regiões compram menos.

### 4. Crescimento forte em 2017 e estabilidade em 2018
O faturamento mensal saiu de cerca de R$ 112 mil em jan/2017 para perto de R$ 1 milhão. O pico foi na **Black Friday de 2017** (+52% em relação a outubro). Em 2018, as vendas ficaram estáveis, entre R$ 0,8 e 1 milhão por mês.

![Faturamento mensal](imagens/faturamento_mensal.png)

### 5. Quase ninguém volta a comprar
**97%** dos clientes fizeram só **um pedido** no período. A empresa depende quase totalmente de clientes novos, o que mostra uma grande oportunidade de fidelização (pós-venda, cupons, e-mail marketing).

### 6. Poucos vendedores fazem a maior parte das vendas
Os **10% maiores vendedores** respondem por **67%** do faturamento, e os 20% maiores por **82%**. É uma concentração típica de curva ABC. Perder um grande vendedor tem impacto alto.

### 7. Outras descobertas
- **Cartão de crédito** responde por **78,5%** do valor pago, com média de 3,5 parcelas. O boleto vem em segundo, com 18%.
- As **10 maiores categorias** somam **62%** do faturamento. Lidera *beleza e saúde* (9,3%), seguida de *relógios e presentes*, que tem o maior preço médio entre as líderes (R$ 199).
- *Móveis de escritório* é a categoria com pior avaliação (nota 3,64, com 22% de notas ruins). A taxa de atraso dela (8%) é parecida com a das outras categorias, então o problema parece estar mais no produto ou na montagem do que na entrega.

---

## Números gerais (pedidos entregues)

| Indicador | Valor |
|---|---:|
| Pedidos | 96.478 |
| Clientes únicos | 93.358 |
| Faturamento (produtos, sem frete) | R$ 13,2 milhões |
| Ticket médio | R$ 137,04 |
| Itens por pedido | 1,14 |
| Tempo médio entre compra e entrega | 12,6 dias |
| Pedidos entregues com atraso | 6,8% |
| Nota média dos clientes | 4,09 de 5 |

---

## Perguntas e consultas

Cada pergunta tem um arquivo `.sql` comentado na pasta [`sql/`](sql/), e o resultado fica em [`resultados/`](resultados/).

| # | Pergunta de negócio | Consulta | Principais técnicas |
|---|---|---|---|
| 01 | Qual o tamanho da operação? | [01_visao_geral.sql](sql/01_visao_geral.sql) | CTE, `COUNT DISTINCT` |
| 02 | As vendas estão crescendo? Tem sazonalidade? | [02_faturamento_mensal.sql](sql/02_faturamento_mensal.sql) | `LAG` (crescimento mês a mês) |
| 03 | Quais categorias mais faturam? | [03_top_categorias.sql](sql/03_top_categorias.sql) | `RANK`, participação com `SUM() OVER` |
| 04 | Onde estão os clientes e quanto pesa o frete? | [04_estados_ticket_frete.sql](sql/04_estados_ticket_frete.sql) | agregação em duas etapas |
| 05 | Onde a entrega demora e atrasa mais? | [05_prazo_e_atraso_por_estado.sql](sql/05_prazo_e_atraso_por_estado.sql) | `julianday`, `CASE`, `HAVING` |
| 06 | O atraso derruba a nota do cliente? | [06_atraso_vs_avaliacao.sql](sql/06_atraso_vs_avaliacao.sql) | faixas com `CASE`, várias CTEs |
| 07 | Como os clientes pagam? | [07_formas_de_pagamento.sql](sql/07_formas_de_pagamento.sql) | `SUM(SUM()) OVER` |
| 08 | Os clientes voltam a comprar? | [08_recompra.sql](sql/08_recompra.sql) | agrupamento por cliente único |
| 09 | As vendas estão concentradas em poucos vendedores? | [09_concentracao_vendedores.sql](sql/09_concentracao_vendedores.sql) | `NTILE`, soma acumulada |
| 10 | Quais categorias têm clientes mais insatisfeitos? | [10_categorias_pior_avaliacao.sql](sql/10_categorias_pior_avaliacao.sql) | `DISTINCT` para evitar duplicidade |

---

## Sobre os dados

Base pública **Brazilian E-Commerce Public Dataset by Olist**, com pedidos feitos entre 2016 e 2018 em vários marketplaces brasileiros. Os dados são reais, mas os nomes de clientes e lojas foram trocados por códigos.

- Fonte: [Kaggle](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e [repositório oficial da Olist no GitHub](https://github.com/olist/work-at-olist-data)
- Tabelas usadas: pedidos, itens, produtos, categorias, clientes, vendedores, pagamentos e avaliações

![Relação entre as tabelas](https://raw.githubusercontent.com/olist/work-at-olist-data/master/images/schema.png)

**Decisões tomadas na análise:**
- Faturamento = valor dos produtos, **sem frete**.
- A maioria das análises usa só pedidos **entregues** (`delivered`), que são 97% do total.
- A análise mensal usa de jan/2017 a ago/2018, porque os meses fora desse período têm poucos pedidos.
- **Atraso** = pedido entregue depois da data prometida ao cliente.
- Quando um pedido tem mais de uma avaliação, uso a média das notas.

---

## Como rodar o projeto

Precisa só do Python 3 instalado.

```bash
# 1. Baixe os CSVs da Olist (link acima) e coloque na pasta dados/

# 2. Crie o banco de dados SQLite (olist.db)
python scripts/montar_banco.py

# 3. Rode todas as consultas (os resultados vão para a pasta resultados/)
python scripts/rodar_consultas.py

# 4. (Opcional) Gere os gráficos
pip install matplotlib
python scripts/gerar_graficos.py
```

Você também pode abrir o arquivo `olist.db` em um programa como o [DB Browser for SQLite](https://sqlitebrowser.org/) e rodar as consultas uma a uma.

## Estrutura

```
├── sql/            # criação das tabelas (00) e as 10 consultas de negócio
├── scripts/        # Python para montar o banco, rodar as consultas e gerar gráficos
├── resultados/     # resultado de cada consulta em CSV
├── imagens/        # gráficos usados neste README
└── dados/          # onde ficam os CSVs da Olist (não versionados)
```

---

Feito por **Iris Mayane**, estudante de Engenharia de Software.
