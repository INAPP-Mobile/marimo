#!/bin/sh
# marimo Railway entrypoint.
#
# Security contract: NEVER --no-token. A marimo edit server is
# arbitrary Python execution; the generated ADMIN_PASSWORD is the
# token password on every boot. If it is somehow unset, generate a
# random one and print it to the deploy logs rather than opening
# the server up.
set -eu

PORT="${PORT:-8080}"
mkdir -p /data

# Seed a welcome notebook on a fresh volume only.
if [ ! -e /data/welcome.py ] && [ -z "$(ls -A /data 2>/dev/null | grep -v '^\.' || true)" ]; then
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

cd /data
exec marimo edit /data \
  --host 0.0.0.0 \
  --port "$PORT" \
  --headless \
  --skip-update-check \
  --token-password-file /tmp/marimo-token
