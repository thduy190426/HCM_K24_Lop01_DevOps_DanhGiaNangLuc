#!/bin/sh
set -e
docker rm -f nginx-tinh >/dev/null 2>&1 || true
MSYS_NO_PATHCONV=1 docker run -d \
  --name nginx-tinh \
  --restart always \
  -p 8083:80 \
  -v "$(pwd)/intern/site:/usr/share/nginx/html:ro" \
  nginx:1.26-alpine