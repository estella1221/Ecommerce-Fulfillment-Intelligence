#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PGDATABASE="${PGDATABASE:-olist}"
mkdir -p data/raw outputs
if [[ ! -f data/raw/olist_orders_dataset.csv ]]; then
  curl -fsSL --retry 2 https://www.kaggle.com/api/v1/datasets/download/olistbr/brazilian-ecommerce -o outputs/olist.zip
  echo '967e41e04fc306fe604e2a693f488995a8b41e5047418f8a5c8e4abd6deca784  outputs/olist.zip' | shasum -a 256 -c -
  unzip -oq outputs/olist.zip 'olist_*' -x '*geolocation*' -d data/raw
fi
Rscript scripts/etl.R
psql -X -v ON_ERROR_STOP=1 -f sql/04_analysis.sql > outputs/analysis.txt
psql -X -v ON_ERROR_STOP=1 -f sql/05_optimization.sql > outputs/plans.txt
Rscript scripts/export.R
Rscript tests/dashboard.R
