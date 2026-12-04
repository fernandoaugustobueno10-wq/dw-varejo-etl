-- ============================================================================
-- ETAPA 2: DDL - STAGING AREA E MODELO DIMENSIONAL (POSTGRESQL 18)
-- Base de dados: dw_varejo
-- ============================================================================

DROP TABLE IF EXISTS stg_venda, stg_cliente, stg_categoria, stg_produto, stg_localidade, stg_funcionario CASCADE;

CREATE TABLE stg_cliente (
    id_cliente INT, nome_cliente VARCHAR(150), cpf VARCHAR(20),
    email VARCHAR(150), telefone VARCHAR(30), data_cadastro VARCHAR(30)
);

CREATE TABLE stg_categoria (
    id_categoria INT, nome_categoria VARCHAR(100)
);

CREATE TABLE stg_produto (
    id_produto INT, nome_produto VARCHAR(150), id_categoria INT, valor_unitario NUMERIC(10, 2)
);

CREATE TABLE stg_localidade (
    id_loja INT, nome_loja VARCHAR(100), cidade VARCHAR(100), uf CHAR(2)
);

CREATE TABLE stg_funcionario (
    id_funcionario INT, nome_funcionario VARCHAR(150), cargo VARCHAR(100), data_admissao VARCHAR(30)
);

CREATE TABLE stg_venda (
    id_venda INT, data_venda VARCHAR(30), id_cliente INT, id_produto INT,
    id_funcionario INT, id_loja INT, quantidade INT, valor_unitario NUMERIC(10, 2), observacao_pedido VARCHAR(255)
);

DROP TABLE IF EXISTS fato_venda, dim_dia, dim_mes, dim_ano, dim_loja, dim_cidade, dim_produto, dim_categoria, dim_cliente, dim_funcionario, dim_canal CASCADE;

CREATE TABLE dim_ano (id_ano SERIAL PRIMARY KEY, ano INT NOT NULL UNIQUE);
CREATE TABLE dim_mes (id_mes SERIAL PRIMARY KEY, id_ano INT NOT NULL REFERENCES dim_ano(id_ano), mes INT NOT NULL, nome_mes VARCHAR(20) NOT NULL, trimestre INT NOT NULL);
CREATE TABLE dim_dia (id_dia SERIAL PRIMARY KEY, id_mes INT NOT NULL REFERENCES dim_mes(id_mes), data_venda DATE NOT NULL UNIQUE, dia INT NOT NULL, dia_semana VARCHAR(20) NOT NULL);
CREATE TABLE dim_cidade (id_cidade SERIAL PRIMARY KEY, nome_cidade VARCHAR(100) NOT NULL, uf CHAR(2) NOT NULL);
CREATE TABLE dim_loja (id_loja INT PRIMARY KEY, id_cidade INT NOT NULL REFERENCES dim_cidade(id_cidade), nome_loja VARCHAR(100) NOT NULL);
CREATE TABLE dim_categoria (id_categoria INT PRIMARY KEY, nome_categoria VARCHAR(100) NOT NULL, tipo_produto VARCHAR(80) NOT NULL);
CREATE TABLE dim_produto (id_produto INT PRIMARY KEY, id_categoria INT NOT NULL REFERENCES dim_categoria(id_categoria), nome_produto VARCHAR(150) NOT NULL, valor_unitario NUMERIC(10, 2) NOT NULL);
CREATE TABLE dim_cliente (id_cliente INT PRIMARY KEY, nome_cliente VARCHAR(150) NOT NULL, email VARCHAR(150));
CREATE TABLE dim_funcionario (id_funcionario INT PRIMARY KEY, nome_funcionario VARCHAR(150) NOT NULL, cargo_atual VARCHAR(100) NOT NULL);
CREATE TABLE dim_canal (id_canal SERIAL PRIMARY KEY, nome_canal VARCHAR(30) NOT NULL UNIQUE);

CREATE TABLE fato_venda (
    id_fato SERIAL PRIMARY KEY,
    id_venda_origem INT NOT NULL UNIQUE,
    id_dia INT NOT NULL REFERENCES dim_dia(id_dia),
    id_cliente INT NOT NULL REFERENCES dim_cliente(id_cliente),
    id_produto INT NOT NULL REFERENCES dim_produto(id_produto),
    id_funcionario INT NOT NULL REFERENCES dim_funcionario(id_funcionario),
    id_loja INT NOT NULL REFERENCES dim_loja(id_loja),
    id_canal INT NOT NULL REFERENCES dim_canal(id_canal),
    quantidade INT NOT NULL,
    valor_total NUMERIC(12, 2) NOT NULL
);
