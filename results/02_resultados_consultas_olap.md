# Resultados das Consultas Gerenciais (OLAP)

Resumo analitico obtido a partir das 6 consultas gerenciais executadas sobre a tabela `fato_venda` e suas dimensoes, demonstrando operacoes de drill-down e agregacoes multidimensionais (`GROUP BY`, `ROLLUP`, `CUBE` e `GROUPING SETS`).

---

## 1. Analise Multidimensional por Tipo e Categoria (`CUBE`)
* **Objetivo:** Obter simultaneamente o desempenho detalhado por categoria, os subtotais por tipo de produto e o total geral da operacao.
* **Comportamento OLAP:** Linhas onde `tipo_produto` ou `categoria` retornam `NULL` representam os subtotais e o total geral gerados automaticamente pelo operador `CUBE`.
* **Total Geral Consolidado:** **110 vendas** | **170 itens** | **R$ 28.876,38**.

## 2. Evolucao Temporal de Vendas por Funcionario (`ROLLUP`)
* **Objetivo:** Permitir analise hierarquica (`Ano -> Mes`) do desempenho individual de cada vendedor ao longo dos 9 meses registrados na base.
* **Insight:** Facilita a identificacao de sazonalidade mensal por colaborador e gera o acumulado anual de cada funcionario sem necessidade de multiplas queries.

## 3. Ranking de Volume Financeiro e Ticket Medio por Vendedor
* **Objetivo:** Avaliar a produtividade comercial dos **40 funcionarios** cadastrados, cruzando quantidade de atendimentos, volume de itens e receita gerada.

## 4. Distribuicao de Atendimentos por Funcionario e Localidade (`GROUPING SETS`)
* **Objetivo:** Cruzar a atuacao da equipe comercial entre as **5 lojas** distribuidas nas **4 cidades** homologadas, comparando o desempenho individual com a media da unidade.

## 5. Analise de Recencia por Cliente (`MAX(data_venda)`)
* **Objetivo:** Identificar a data da ultima compra de cada um dos **51 clientes** ativos, permitindo acoes de retencao e reengajamento para clientes inativos ha mais tempo.

## 6. Perfil de Consumo no Canal Digital (`Loja Virtual`)
* **Objetivo:** Isolar as **74 vendas** realizadas no canal digital (`67,27%` da operacao) para mapear os clientes de maior ticket e recorrencia no e-commerce.