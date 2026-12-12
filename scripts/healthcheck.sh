#!/bin/sh
set -eu
cd "$(dirname "$0")/.."

docker compose --project-name moodle exec -T moodle sh -ec '
    curl -fsS --max-time 10 -o /dev/null \
        -H "Host: $MOODLE_DOMAIN" -H "X-Forwarded-Proto: https" \
        http://127.0.0.1/login/index.php
'
docker compose --project-name moodle exec -T db sh -ec '
    pg_isready -h 127.0.0.1 -U "$POSTGRES_USER" -d "$POSTGRES_DB"
'
docker compose --project-name moodle exec -T redis sh -ec '
    REDISCLI_AUTH="$REDIS_PASSWORD" redis-cli ping | grep -qx PONG
'
docker compose --project-name moodle ps --status running --services cron | grep -qx cron
printf '%s\n' 'Web, PostgreSQL, Redis e contêiner cron disponíveis.'
