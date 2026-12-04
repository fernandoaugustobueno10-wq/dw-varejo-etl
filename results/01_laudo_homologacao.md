# Laudo de Homologacao e Auditoria de Dados (Data Quality)

Este documento registra as evidencias da validacao executada apos o carregamento da camada dimensional (`dw_varejo`), confrontando os numeros do banco operacional **SQL Server (`ADS`)** com o Data Warehouse no **PostgreSQL 18**.

---

## 1. Confronto Financeiro e Volumetrico (Origem vs. Destino)

| Metrica Auditada | Origem (SQL Server / Staging) | Destino (PostgreSQL / DW) | Diferenca | Status |
| :--- | :---: | :---: | :---: | :---: |
| **Total de Vendas (`COUNT`)** | 110 | 110 | 0 | Aprovado |
| **Total de Itens (`SUM(quantidade)`)** | 170 | 170 | 0 | Aprovado |
| **Faturamento Total (`SUM(valor_total)`)** | R$ 28.876,38 | R$ 28.876,38 | R$ 0,00 | Aprovado |

---

## 2. Distribuicao por Canal de Venda (Regra de Negocio ETL)

Como o banco operacional nao possuia coluna explicita para o canal, a regra de transformacao classificou as 110 transacoes da seguinte forma:

| Canal de Venda | Quantidade de Vendas | Percentual (%) |
| :--- | :---: | :---: |
| **Loja Virtual** | 74 | 67,27% |
| **Loja Fisica** | 36 | 32,73% |
| **Total Geral** | **110** | **100,00%** |

---

## 3. Integridade Referencial (Chaves Orfas e Inconsistencias)

| Verificacao de Integridade | Registros Invalidos | Status |
| :--- | :---: | :---: |
| Chaves sem correspondencia em `dim_cliente` | 0 | Integro |
| Chaves sem correspondencia em `dim_produto` | 0 | Integro |
| Chaves sem correspondencia em `dim_funcionario` | 0 | Integro |
| Chaves sem correspondencia em `dim_loja` | 0 | Integro |
| Chaves sem correspondencia em `dim_dia` | 0 | Integro |
| Datas inconsistentes ou fora do periodo | 0 | Integro |

---

## 4. Contagem Final de Registros por Tabela no DW

| Camada | Tabela | Quantidade de Registros |
| :--- | :--- | :---: |
| **Fato** | `fato_venda` | **110** |
| **Dimensao** | `dim_produto` | 68 |
| **Dimensao** | `dim_cliente` | 51 |
| **Dimensao** | `dim_dia` | 44 |
| **Dimensao** | `dim_funcionario` | 40 |
| **Dimensao** | `dim_mes` | 9 |
| **Dimensao** | `dim_categoria` | 8 |
| **Dimensao** | `dim_loja` | 5 |
| **Dimensao** | `dim_cidade` | 4 |
| **Dimensao** | `dim_canal` | 2 |
| **Dimensao** | `dim_ano` | 1 |