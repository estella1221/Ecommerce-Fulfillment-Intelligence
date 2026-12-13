#!/usr/bin/env bash
# Challenge the real loader with a conflicting customer key inside its transaction.
set -euo pipefail
export PGDATABASE="${PGDATABASE:-olist}"
sed '/^INSERT INTO customers SELECT DISTINCT/a\
INSERT INTO customers SELECT * FROM customers LIMIT 1;
' outputs/load.sql > outputs/conflict.sql
before=$(psql -XAtc "SELECT 'fulfillment.order_fact'::regclass::oid")
if psql -X -v ON_ERROR_STOP=1 -v VERBOSITY=verbose -f outputs/conflict.sql > outputs/conflict.log 2>&1; then
  echo "Expected a duplicate key error" >&2
  exit 1
fi
grep -q '23505' outputs/conflict.log
after=$(psql -XAtc "SELECT 'fulfillment.order_fact'::regclass::oid")
test "$before" = "$after"
psql -X -v ON_ERROR_STOP=1 -f tests/integrity.sql
