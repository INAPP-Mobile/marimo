#!/bin/sh
# marimo Railway entrypoint.
#
# Security contract: NEVER --no-token. A marimo edit server is
# arbitrary Python execution; the generated ADMIN_PASSWORD is the
# token password on every boot. If it is somehow unset, generate a
# random one and print it to the deploy logs rather than opening
# the server up.
set -eu

# Upstream image sets the deprecated name; silence the warning spam.
unset MARIMO_SKIP_UPDATE_CHECK || true

PORT="${PORT:-8080}"
mkdir -p /data

# Seed a welcome notebook on a fresh volume only.
if [ ! -e /data/welcome.py ] && [ -z "$(ls /data/*.py 2>/dev/null || true)" ]; then
  cp /railway-welcome.py /data/welcome.py
  echo "marimo: seeded welcome.py on fresh volume"
fi

# Upstream tutorials, read from the image, visible in the workspace.
if [ -d /app/tutorials ] && [ ! -e /data/tutorials ]; then
  ln -s /app/tutorials /data/tutorials
fi

if [ -z "${ADMIN_PASSWORD:-}" ]; then
  ADMIN_PASSWORD="$(head -c 24 /dev/urandom | od -An -tx1 | tr -d ' \n')"
  echo "marimo: ADMIN_PASSWORD unset; generated token password for this boot: $ADMIN_PASSWORD"
fi
printf '%s' "$ADMIN_PASSWORD" > /tmp/marimo-token
chmod 600 /tmp/marimo-token

# Behind Railway's TLS-terminating proxy the server sees http:// while
# the browser Origin is https://, and marimo's WebSocket origin check
# rejects the kernel connection ("kernel not found"). Allow the public
# origin explicitly, derived from the live domain on every boot.
ALLOW_ORIGINS=""
if [ -n "${RAILWAY_PUBLIC_DOMAIN:-}" ]; then
  ALLOW_ORIGINS="--allow-origins https://${RAILWAY_PUBLIC_DOMAIN}"
fi

cd /data
# shellcheck disable=SC2086
exec marimo edit /data \
  --host 0.0.0.0 \
  --port "$PORT" \
  --headless \
  --skip-update-check \
  $ALLOW_ORIGINS \
  --token-password-file /tmp/marimo-token
