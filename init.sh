set -eu
for f in 02_schema 03_seed 07_indexes 08_roles; do psql -v ON_ERROR_STOP=1 -U "$POSTGRES_USER" -d "$POSTGRES_DB" -f "/project/sql/$f.sql"; done
