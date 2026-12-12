#!/bin/sh
set -eu

repo=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)

systemctl is-active --quiet cron
install -m 0755 "$repo/scripts/renew-certificate.sh" /opt/moodle/scripts/renew-certificate.sh
/bin/sh /opt/moodle/scripts/renew-certificate.sh
install -m 0644 "$repo/deploy/nginx/moodle-certbot.cron" /etc/cron.d/moodle-certbot
printf '%s\n' 'Renovação automática do certificado Moodle agendada.'
