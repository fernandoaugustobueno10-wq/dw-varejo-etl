-- ============================================================================
-- ETAPA 5: HOMOLOGAÇÃO E AUDITORIA DE QUALIDADE DE DADOS (DATA QUALITY)
-- ============================================================================

SELECT 'Staging (Origem)' AS camada, COUNT(*) AS total_vendas, SUM(quantidade) AS total_itens, SUM(quantidade * valor_unitario) AS faturamento_total FROM stg_venda
UNION ALL
SELECT 'DW (fato_venda)' AS camada, COUNT(*) AS total_vendas, SUM(quantidade) AS total_itens, SUM(valor_total) AS faturamento_total FROM fato_venda;

SELECT c.nome_canal, COUNT(f.id_fato) AS qtd_vendas, SUM(f.quantidade) AS qtd_itens, SUM(f.valor_total) AS faturamento
FROM fato_venda f JOIN dim_canal c ON f.id_canal = c.id_canal
GROUP BY c.nome_canal ORDER BY qtd_vendas DESC;

SELECT
    COUNT(*) FILTER (WHERE id_cliente IS NULL) AS orfaos_cliente,
    COUNT(*) FILTER (WHERE id_produto IS NULL) AS orfaos_produto,
    COUNT(*) FILTER (WHERE id_funcionario IS NULL) AS orfaos_funcionario,
    COUNT(*) FILTER (WHERE id_loja IS NULL) AS orfaos_loja,
    COUNT(*) FILTER (WHERE id_dia IS NULL) AS orfaos_dia,
    COUNT(*) FILTER (WHERE id_canal IS NULL) AS orfaos_canal
FROM fato_venda;

SELECT 'dim_ano' AS tabela, COUNT(*) AS registros FROM dim_ano UNION ALL
SELECT 'dim_mes', COUNT(*) FROM dim_mes UNION ALL
SELECT 'dim_dia', COUNT(*) FROM dim_dia UNION ALL
SELECT 'dim_cidade', COUNT(*) FROM dim_cidade UNION ALL
SELECT 'dim_loja', COUNT(*) FROM dim_loja UNION ALL
SELECT 'dim_categoria', COUNT(*) FROM dim_categoria UNION ALL
SELECT 'dim_produto', COUNT(*) FROM dim_produto UNION ALL
SELECT 'dim_cliente', COUNT(*) FROM dim_cliente UNION ALL
SELECT 'dim_funcionario', COUNT(*) FROM dim_funcionario UNION ALL
SELECT 'dim_canal', COUNT(*) FROM dim_canal UNION ALL
SELECT 'fato_venda', COUNT(*) FROM fato_venda;
