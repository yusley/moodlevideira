#!/bin/sh
set -eu

override=$(realpath "$(dirname "$0")/docker-compose.override.yml")
cd /root/familiavideira
for existing in compose.override.yaml compose.override.yml docker-compose.override.yaml docker-compose.override.yml; do
    if [ -e "$existing" ] || [ -L "$existing" ]; then
        printf 'Arquivo de override já existe: %s\n' "$existing" >&2
        exit 1
    fi
done

curl -fsS --max-time 10 -o /dev/null https://familiavideira.com/
docker compose -f docker-compose.yml -f "$override" config --quiet
install -m 0644 "$override" docker-compose.override.yml

rollback() {
    printf '%s\n' 'Falha na ativação. Restaurando o Compose anterior do Nginx.' >&2
    mv -- docker-compose.override.yml \
        "/opt/moodle/backups/nginx-override-failed-$(date -u +%Y%m%dT%H%M%SZ).yml"
    timeout 90 docker compose -f docker-compose.yml up -d --no-deps --pull never nginx
    docker exec familiavideira-nginx-1 nginx -t
    curl -fsS --max-time 10 -o /dev/null https://familiavideira.com/
}

if timeout 90 docker compose -f docker-compose.yml -f docker-compose.override.yml \
        up -d --no-deps --pull never nginx &&
    docker exec familiavideira-nginx-1 nginx -t &&
    curl -fsS --retry 3 --retry-delay 2 --max-time 8 -o /dev/null \
        -w 'Site principal: HTTP %{http_code}\n' https://familiavideira.com/ &&
    curl -fsS --retry 3 --retry-delay 2 --max-time 8 -o /dev/null \
        -w 'Moodle: HTTP %{http_code}\n' https://cursos.familiavideira.com/login/index.php; then
    exit 0
fi

rollback
exit 1
