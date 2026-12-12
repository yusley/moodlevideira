#!/bin/sh
set -eu
umask 077
cd "$(dirname "$0")/.."

if [ ! -f .env ]; then
    envfile=$(mktemp .env.XXXXXXXX)
    trap 'rm -f -- "$envfile"' EXIT
    sed '/^\(POSTGRES_PASSWORD\|REDIS_PASSWORD\|MOODLE_ADMIN_PASSWORD\)=/d' .env.example > "$envfile"
    printf 'POSTGRES_PASSWORD=%s\nREDIS_PASSWORD=%s\nMOODLE_ADMIN_PASSWORD=Aa1!%s\n' \
        "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" "$(openssl rand -hex 32)" >> "$envfile"
    ln "$envfile" .env
    rm -f -- "$envfile"
    trap - EXIT
fi
chmod 0600 .env

set -a
. ./.env
set +a
: "${MOODLE_ADMIN_PASSWORD:?Defina MOODLE_ADMIN_PASSWORD no arquivo .env}"

docker compose --project-name moodle config --quiet
docker compose --project-name moodle build moodle
docker compose --project-name moodle up -d --wait db redis

installed=$(docker compose --project-name moodle exec -T db psql -X -v ON_ERROR_STOP=1 \
    -U "$POSTGRES_USER" -d "$POSTGRES_DB" -Atqc \
    "SELECT to_regclass('public.mdl_course') IS NOT NULL")
if [ "$installed" = t ]; then
    docker compose --project-name moodle run --no-deps --rm -T --user www-data moodle \
        php admin/cli/check_database_schema.php
    exit 0
fi

docker compose --project-name moodle run --no-deps --rm -T --user www-data \
    -e MOODLE_ADMIN_PASSWORD moodle sh -ec '
    if [ "$MOODLE_LANG" = pt_br ] && [ ! -f /var/moodledata/lang/pt_br/moodle.php ]; then
        archive=$(mktemp)
        trap '\''rm -f "$archive"'\'' EXIT
        mkdir -p /var/moodledata/lang
        curl -fsSL --retry 2 --max-time 120 \
            https://download.moodle.org/download.php/direct/langpack/5.3/pt_br.zip -o "$archive"
        php -r '\''$zip = new ZipArchive(); if ($zip->open($argv[1]) !== true || !$zip->extractTo($argv[2])) { exit(1); }'\'' \
            "$archive" /var/moodledata/lang
        test -f /var/moodledata/lang/pt_br/moodle.php
    fi
    php -r '\''
        $argv = $_SERVER["argv"] = ["admin/cli/install_database.php", "--agree-license",
            "--lang=" . getenv("MOODLE_LANG"), "--adminpass=" . getenv("MOODLE_ADMIN_PASSWORD"),
            "--fullname=Escola Videira", "--shortname=Videira"];
        require "admin/cli/install_database.php";
    '\''
'
