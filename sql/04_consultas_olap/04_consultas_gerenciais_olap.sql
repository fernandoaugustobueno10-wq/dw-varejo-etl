-- ============================================================================
-- ETAPA 4: CONSULTAS GERENCIAIS E OPERAÇÕES OLAP (CUBE, ROLLUP, GROUPING SETS)
-- ============================================================================

-- 1. Vendas por Tipo e Categoria (CUBE)
SELECT COALESCE(c.tipo_produto, 'TOTAL GERAL') AS tipo_produto, COALESCE(c.nome_categoria, 'Subtotal Tipo') AS categoria,
       COUNT(f.id_fato) AS qtd_vendas, SUM(f.quantidade) AS total_itens, SUM(f.valor_total) AS faturamento_total
FROM fato_venda f
JOIN dim_produto p ON f.id_produto = p.id_produto
JOIN dim_categoria c ON p.id_categoria = c.id_categoria
GROUP BY CUBE (c.tipo_produto, c.nome_categoria)
ORDER BY c.tipo_produto NULLS LAST, c.nome_categoria NULLS LAST;

-- 2. Vendas por Funcionário e Tempo (ROLLUP)
SELECT fn.nome_funcionario, a.ano, m.nome_mes, COUNT(f.id_fato) AS total_vendas, SUM(f.valor_total) AS valor_vendido
FROM fato_venda f
JOIN dim_funcionario fn ON f.id_funcionario = fn.id_funcionario
JOIN dim_dia d ON f.id_dia = d.id_dia
JOIN dim_mes m ON d.id_mes = m.id_mes
JOIN dim_ano a ON m.id_ano = a.id_ano
GROUP BY ROLLUP (fn.nome_funcionario, a.ano, m.nome_mes)
ORDER BY fn.nome_funcionario NULLS LAST, a.ano NULLS LAST, m.nome_mes NULLS LAST;

-- 3. Volume de vendas por Funcionário
SELECT fn.nome_funcionario, fn.cargo_atual, COUNT(f.id_fato) AS qtd_vendas, SUM(f.quantidade) AS itens_vendidos,
       SUM(f.valor_total) AS faturamento_total, ROUND(AVG(f.valor_total), 2) AS ticket_medio
FROM fato_venda f JOIN dim_funcionario fn ON f.id_funcionario = fn.id_funcionario
GROUP BY fn.nome_funcionario, fn.cargo_atual ORDER BY faturamento_total DESC;

-- 4. Atendimentos por Funcionário e Localidade (GROUPING SETS)
SELECT COALESCE(cid.uf, 'Todas UFs') AS uf, COALESCE(l.nome_loja, 'Todas Lojas') AS loja,
       COALESCE(fn.nome_funcionario, 'Todos Funcionários') AS funcionario, COUNT(f.id_fato) AS qtd_atendimentos, SUM(f.valor_total) AS receita_gerada
FROM fato_venda f
JOIN dim_loja l ON f.id_loja = l.id_loja
JOIN dim_cidade cid ON l.id_cidade = cid.id_cidade
JOIN dim_funcionario fn ON f.id_funcionario = fn.id_funcionario
GROUP BY GROUPING SETS ((cid.uf, l.nome_loja, fn.nome_funcionario), (cid.uf, l.nome_loja), ())
ORDER BY cid.uf NULLS LAST, l.nome_loja NULLS LAST, receita_gerada DESC;

-- 5. Últimas vendas por Cliente
SELECT cli.nome_cliente, MAX(d.data_venda) AS data_ultima_compra, COUNT(f.id_fato) AS total_compras, SUM(f.valor_total) AS total_gasto
FROM fato_venda f JOIN dim_cliente cli ON f.id_cliente = cli.id_cliente JOIN dim_dia d ON f.id_dia = d.id_dia
GROUP BY cli.nome_cliente ORDER BY data_ultima_compra DESC, total_gasto DESC;

-- 6. Clientes com maior compra na Loja Virtual
SELECT cli.nome_cliente, can.nome_canal, COUNT(f.id_fato) AS compras_virtuais, SUM(f.quantidade) AS itens_comprados, SUM(f.valor_total) AS valor_total_virtual
FROM fato_venda f JOIN dim_cliente cli ON f.id_cliente = cli.id_cliente JOIN dim_canal can ON f.id_canal = can.id_canal
WHERE can.nome_canal = 'Loja virtual'
GROUP BY cli.nome_cliente, can.nome_canal ORDER BY valor_total_virtual DESC;
