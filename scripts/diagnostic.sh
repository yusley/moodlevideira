#!/bin/sh
set -eu

uname -smr
cat /etc/os-release
nproc
free -h
df -h / /opt
docker version --format '{{.Server.Version}}'
docker compose version
docker ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
docker stats --no-stream
docker network ls
docker volume ls
ss -lntup
if command -v ufw >/dev/null 2>&1; then
    ufw status
fi

proxy=familiavideira-nginx-1
docker inspect --type container --format 'Compose: {{index .Config.Labels "com.docker.compose.project.config_files"}}
Redes: {{range $name, $network := .NetworkSettings.Networks}}{{$name}} {{end}}
Montagens: {{range .Mounts}}{{println .Source "->" .Destination}}{{end}}' "$proxy"
docker exec "$proxy" nginx -v
docker ps -a --filter label=com.docker.compose.project=familiavideira \
    --filter label=com.docker.compose.service=certbot --format '{{.Image}} {{.Status}}'
docker exec "$proxy" cat /etc/letsencrypt/live/familiavideira.com/fullchain.pem |
    openssl x509 -noout -issuer -enddate -ext subjectAltName
getent ahosts cursos.familiavideira.com
