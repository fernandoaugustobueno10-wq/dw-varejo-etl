@echo off
echo ============================================================================
echo INICIANDO PIPELINE ETL: SQL SERVER (ADS) -> POSTGRESQL 18 (dw_varejo)
echo ============================================================================

mkdir csv_temp 2>nul

echo [1/4] Extraindo tabelas do SQL Server via sqlcmd...
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_cliente, nome_cliente, cpf, email, telefone, data_cadastro FROM cliente" -o "csv_temp\clientes.csv"
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_categoria, nome_categoria FROM categoria" -o "csv_temp\categorias.csv"
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_produto, nome_produto, id_categoria, valor_unitario FROM produto" -o "csv_temp\produtos.csv"
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_loja, nome_loja, cidade, uf FROM localidade" -o "csv_temp\localidades.csv"
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_funcionario, nome_funcionario, cargo, data_admissao FROM funcionario" -o "csv_temp\funcionarios.csv"
sqlcmd -S localhost -d ADS -E -s"," -W -Q "SET NOCOUNT ON; SELECT id_venda, data_venda, id_cliente, id_produto, id_funcionario, id_loja, quantidade, valor_unitario, observacao_pedido FROM venda" -o "csv_temp\vendas.csv"

echo [2/4] Criando estruturas de Staging e DW no PostgreSQL...
psql -U postgres -d dw_varejo -f "..\sql\02_ddl_staging_dw\02_ddl_staging_e_dw.sql"

echo [3/4] Carregando CSVs na Staging Area...
psql -U postgres -d dw_varejo -c "\copy stg_cliente FROM 'csv_temp\clientes.csv' CSV HEADER"
psql -U postgres -d dw_varejo -c "\copy stg_categoria FROM 'csv_temp\categorias.csv' CSV HEADER"
psql -U postgres -d dw_varejo -c "\copy stg_produto FROM 'csv_temp\produtos.csv' CSV HEADER"
psql -U postgres -d dw_varejo -c "\copy stg_localidade FROM 'csv_temp\localidades.csv' CSV HEADER"
psql -U postgres -d dw_varejo -c "\copy stg_funcionario FROM 'csv_temp\funcionarios.csv' CSV HEADER"
psql -U postgres -d dw_varejo -c "\copy stg_venda FROM 'csv_temp\vendas.csv' CSV HEADER"

echo [4/4] Executando transformacoes, carga dimensional e homologacao...
psql -U postgres -d dw_varejo -f "..\sql\03_etl_transformacao\03_etl_carga_dw.sql"
psql -U postgres -d dw_varejo -f "..\sql\05_homologacao\05_homologacao_dados.sql"

echo PROCESSO ETL FINALIZADO COM SUCESSO!
pause
