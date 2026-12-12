#!/bin/sh
set -eu
umask 077

cd /root/familiavideira
exec 9>/opt/moodle/backups/certificate-renewal.lock
flock -n 9 || exit 0

marker=deploy/certbot/letsencrypt/.moodle-reload-pending
result=0
docker compose run -T --rm --no-deps --entrypoint certbot certbot \
    renew --cert-name cursos.familiavideira.com --non-interactive \
    --no-directory-hooks --quiet \
    --deploy-hook 'touch /etc/letsencrypt/.moodle-reload-pending' || result=$?

if [ -f "$marker" ]; then
    docker exec familiavideira-nginx-1 nginx -t
    docker exec familiavideira-nginx-1 nginx -s reload
    rm -f -- "$marker"
fi

exit "$result"
