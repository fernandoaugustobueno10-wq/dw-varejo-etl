-- ============================================================================
-- ETAPA 3: TRANSFORMAÇÃO E CARGA (STAGING -> DIMENSÕES -> FATO_VENDA)
-- ============================================================================

INSERT INTO dim_canal (nome_canal) VALUES ('Loja física'), ('Loja virtual');

INSERT INTO dim_ano (ano)
SELECT DISTINCT EXTRACT(YEAR FROM CAST(data_venda AS DATE))::INT FROM stg_venda;

INSERT INTO dim_mes (id_ano, mes, nome_mes, trimestre)
SELECT DISTINCT a.id_ano, EXTRACT(MONTH FROM CAST(v.data_venda AS DATE))::INT, TO_CHAR(CAST(v.data_venda AS DATE), 'TMMonth'), EXTRACT(QUARTER FROM CAST(v.data_venda AS DATE))::INT
FROM stg_venda v JOIN dim_ano a ON a.ano = EXTRACT(YEAR FROM CAST(v.data_venda AS DATE))::INT;

INSERT INTO dim_dia (id_mes, data_venda, dia, dia_semana)
SELECT DISTINCT m.id_mes, CAST(v.data_venda AS DATE), EXTRACT(DAY FROM CAST(v.data_venda AS DATE))::INT, TO_CHAR(CAST(v.data_venda AS DATE), 'TMDay')
FROM stg_venda v
JOIN dim_ano a ON a.ano = EXTRACT(YEAR FROM CAST(v.data_venda AS DATE))::INT
JOIN dim_mes m ON m.id_ano = a.id_ano AND m.mes = EXTRACT(MONTH FROM CAST(v.data_venda AS DATE))::INT;

INSERT INTO dim_cidade (nome_cidade, uf)
SELECT DISTINCT INITCAP(TRIM(cidade)), UPPER(TRIM(uf)) FROM stg_localidade;

INSERT INTO dim_loja (id_loja, id_cidade, nome_loja)
SELECT l.id_loja, c.id_cidade, INITCAP(TRIM(l.nome_loja))
FROM stg_localidade l JOIN dim_cidade c ON c.nome_cidade = INITCAP(TRIM(l.cidade)) AND c.uf = UPPER(TRIM(l.uf));

INSERT INTO dim_categoria (id_categoria, nome_categoria, tipo_produto)
SELECT id_categoria, INITCAP(TRIM(nome_categoria)),
    CASE
        WHEN LOWER(nome_categoria) IN ('eletrônicos', 'informática', 'periféricos') THEN 'Tecnologia'
        WHEN LOWER(nome_categoria) IN ('móveis', 'decoração') THEN 'Casa e Escritório'
        ELSE 'Varejo Geral'
    END
FROM stg_categoria;

INSERT INTO dim_produto (id_produto, id_categoria, nome_produto, valor_unitario)
SELECT id_produto, id_categoria, TRIM(nome_produto), COALESCE(valor_unitario, 0.00) FROM stg_produto;

INSERT INTO dim_cliente (id_cliente, nome_cliente, email)
SELECT id_cliente, INITCAP(TRIM(nome_cliente)), COALESCE(NULLIF(TRIM(email), ''), 'nao_informado@varejo.com') FROM stg_cliente;

INSERT INTO dim_funcionario (id_funcionario, nome_funcionario, cargo_atual)
SELECT id_funcionario, INITCAP(TRIM(nome_funcionario)), COALESCE(NULLIF(INITCAP(TRIM(cargo)), ''), 'Vendedor') FROM stg_funcionario;

INSERT INTO fato_venda (id_venda_origem, id_dia, id_cliente, id_produto, id_funcionario, id_loja, id_canal, quantidade, valor_total)
SELECT
    v.id_venda, d.id_dia, v.id_cliente, v.id_produto, v.id_funcionario, v.id_loja,
    CASE
        WHEN LOWER(COALESCE(v.observacao_pedido, '')) LIKE '%online%'
          OR LOWER(COALESCE(v.observacao_pedido, '')) LIKE '%site%'
          OR LOWER(COALESCE(v.observacao_pedido, '')) LIKE '%app%'
          OR v.id_loja IS NULL
        THEN (SELECT id_canal FROM dim_canal WHERE nome_canal = 'Loja virtual')
        ELSE (SELECT id_canal FROM dim_canal WHERE nome_canal = 'Loja física')
    END,
    v.quantidade, (v.quantidade * v.valor_unitario)
FROM stg_venda v JOIN dim_dia d ON d.data_venda = CAST(v.data_venda AS DATE);
