@'
# 📊 Data Warehouse & Processo ETL — Varejo (SQL Server para PostgreSQL)

Projeto acadêmico (Disciplina DS340) focado na construção de uma solução completa de Business Intelligence e Engenharia de Dados. O objetivo é extrair dados transacionais de um sistema operacional (OLTP) em **SQL Server** e estruturá-los em um **Data Warehouse (OLAP)** no **PostgreSQL 18**, permitindo análises históricas e gerenciais sem impactar o ambiente de produção.

---

## 🏗️ Arquitetura da Solução

O fluxo de dados segue uma pipeline ETL desacoplada em lotes (batch):

```text
[SQL Server (Base: ADS)] 
       │
       ▼ (Extração via sqlcmd)
 [Arquivos CSV] 
       │
       ▼ (Carga via psql)
[Staging Area (PostgreSQL)] 
       │
       ▼ (Limpeza, Tipagem e Regras de Negócio)
[Modelo Dimensional: 10 Dimensões + FATO_VENDA (Base: dw_varejo)]
       │
       ▼
[Consultas Gerenciais OLAP (CUBE, ROLLUP, GROUPING SETS)]