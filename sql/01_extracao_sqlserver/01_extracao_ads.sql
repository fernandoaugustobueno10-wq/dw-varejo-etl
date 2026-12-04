-- ============================================================================
-- ETAPA 1: EXTRAÇÃO DO BANCO OPERACIONAL (SQL SERVER - BASE: ADS)
-- Executado via sqlcmd para exportação em arquivos CSV
-- ============================================================================

USE ADS;
GO

SELECT id_cliente, nome_cliente, cpf, email, telefone, data_cadastro FROM cliente;
SELECT id_categoria, nome_categoria FROM categoria;
SELECT id_produto, nome_produto, id_categoria, valor_unitario FROM produto;
SELECT id_loja, nome_loja, cidade, uf FROM localidade;
SELECT id_funcionario, nome_funcionario, cargo, data_admissao FROM funcionario;
SELECT id_venda, data_venda, id_cliente, id_produto, id_funcionario, id_loja, quantidade, valor_unitario, observacao_pedido FROM venda;
GO
