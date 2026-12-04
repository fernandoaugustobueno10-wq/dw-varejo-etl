# Arquitetura Dimensional, Decisoes de Projeto e Dicionario de Dados

Este documento detalha as escolhas de engenharia de dados aplicadas na construcao do Data Warehouse **dw_varejo** (PostgreSQL 18) a partir do sistema transacional **ADS** (SQL Server).

---

## 1. Diagrama do Modelo Dimensional (Snowflake Schema)

```mermaid
erDiagram
    fato_venda {
        int id_fato PK
        int id_venda_origem UK
        int id_dia FK
        int id_cliente FK
        int id_produto FK
        int id_funcionario FK
        int id_loja FK
        int id_canal FK
        int quantidade
        numeric valor_total
    }
    dim_dia {
        int id_dia PK
        int id_mes FK
        date data_venda UK
        int dia
        varchar dia_semana
    }
    dim_mes {
        int id_mes PK
        int id_ano FK
        int mes
        varchar nome_mes
        int trimestre
    }
    dim_ano {
        int id_ano PK
        int ano UK
    }
    dim_produto {
        int id_produto PK
        int id_categoria FK
        varchar nome_produto
        numeric valor_unitario
    }
    dim_categoria {
        int id_categoria PK
        varchar nome_categoria
        varchar tipo_produto
    }
    dim_loja {
        int id_loja PK
        int id_cidade FK
        varchar nome_loja
    }
    dim_cidade {
        int id_cidade PK
        varchar nome_cidade
        char uf
    }
    dim_cliente {
        int id_cliente PK
        varchar nome_cliente
        varchar email
    }
    dim_funcionario {
        int id_funcionario PK
        varchar nome_funcionario
        varchar cargo_atual
    }
    dim_canal {
        int id_canal PK
        varchar nome_canal UK
    }

    dim_ano ||--o{ dim_mes : "contem"
    dim_mes ||--o{ dim_dia : "contem"
    dim_dia ||--o{ fato_venda : "data da venda"
    dim_categoria ||--o{ dim_produto : "agrupa"
    dim_produto ||--o{ fato_venda : "item vendido"
    dim_cidade ||--o{ dim_loja : "localiza"
    dim_loja ||--o{ fato_venda : "unidade"
    dim_cliente ||--o{ fato_venda : "comprador"
    dim_funcionario ||--o{ fato_venda : "vendedor"
    dim_canal ||--o{ fato_venda : "canal"