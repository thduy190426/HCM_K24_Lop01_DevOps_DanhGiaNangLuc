#!/bin/sh
set -e
docker rm -f pg-csv >/dev/null 2>&1 || true
MSYS_NO_PATHCONV=1 docker run -d \
  --name pg-csv \
  --restart unless-stopped \
  -p 5435:5432 \
  -e POSTGRES_DB=baocao \
  -e POSTGRES_USER=baocao \
  -e POSTGRES_PASSWORD=csv2026 \
  -v pgdata-csv:/var/lib/postgresql/data \
  postgres:15-alpine