#!/bin/bash
set -euo pipefail

until mysqladmin ping \
    --host="${DB_HOST}" \
    --port="${DB_PORT:-3306}" \
    --user="${DB_USER}" \
    --password="${DB_PASSWORD}" \
    --silent; do
    echo "MariaDB todavía no está disponible; reintentando..." >&2
    sleep 2
done

mkdir -p /home/Shinobi

preserved_dir=$(mktemp -d)
for relative_path in \
    conf.json \
    super.json \
    plugins/codeproject-ai-1-0-0/conf.json; do
    if [[ -f "/home/Shinobi/${relative_path}" ]]; then
        mkdir -p "${preserved_dir}/$(dirname "${relative_path}")"
        cp -a "/home/Shinobi/${relative_path}" "${preserved_dir}/${relative_path}"
    fi
done

cp -a -R /opt/shinobi/. /home/Shinobi

if [[ -n "$(find "${preserved_dir}" -type f -print -quit)" ]]; then
    cp -a -R "${preserved_dir}/." /home/Shinobi
fi
rm -rf "${preserved_dir}"

if [[ ! -f /home/Shinobi/conf.json ]]; then
    cp /home/Shinobi/conf.sample.json /home/Shinobi/conf.json
fi

if [[ ! -f /home/Shinobi/super.json ]]; then
    cp /home/Shinobi/super.sample.json /home/Shinobi/super.json
    echo "Superusuario inicial: admin@shinobi.video / admin"
fi

db_config=$(node -e '
const env = process.env;
process.stdout.write(JSON.stringify({
    host: env.DB_HOST,
    user: env.DB_USER,
    password: env.DB_PASSWORD,
    database: env.DB_DATABASE,
    port: Number(env.DB_PORT || 3306)
}));
')

node tools/modifyConfiguration.js "addToConfig={\"db\":${db_config}}"

exec pm2-runtime camera.js
