#!/usr/bin/env bash
# Roda toda a Fase 1 em sequência: cria as tabelas no DuckDB e exporta para saida/.
# Use: bash sql/run.sh
set -euo pipefail
cd "$(dirname "$0")/.."

duckdb olist.duckdb <<'EOF'
.read sql/01_fato_pedidos.sql
.read sql/02_dim_clientes.sql
.read sql/03_dim_produtos.sql
.read sql/04_dim_vendedores.sql
.read sql/05_pagamentos.sql
.read sql/06_export.sql
.read sql/07_checagem.sql
EOF
