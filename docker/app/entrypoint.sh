#!/usr/bin/env sh
set -eu

SRC_DIR="/var/www-base"
TARGET_DIR="/var/www"

if [ ! -f "${TARGET_DIR}/artisan" ]; then
  mkdir -p "${TARGET_DIR}"
  cp -a "${SRC_DIR}/." "${TARGET_DIR}/"
fi

cd "${TARGET_DIR}"

mkdir -p storage bootstrap/cache
chmod -R ug+rwx storage bootstrap/cache

if [ -f ".env.${APP_ENV:-prod}" ] && [ ! -f ".env" ]; then
  cp ".env.${APP_ENV}" .env
fi

if [ "${APP_ENV:-production}" = "production" ] || [ "${APP_ENV:-production}" = "prod" ]; then
  php artisan storage:link || true
  php artisan config:cache
  php artisan route:cache
  php artisan view:cache
fi

exec "$@"
