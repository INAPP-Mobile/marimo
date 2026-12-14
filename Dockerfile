# marimo — Railway wrapper
#
# Upstream: marimo-team/marimo v0.26.1 (Apache-2.0), 24k+ stars. A
# reactive Python notebook: run a cell and dependent cells re-run
# automatically. Notebooks are pure Python files, with built-in SQL,
# interactive UI elements, and pandas/numpy/altair in the -sql image.
# Single service, no database — notebooks live on one volume.
#
# Pin: manifest-list digest for the 0.26.1-sql tag (the -sql variant
# extends -data: marimo[recommended,lsp,sql] + pandas + numpy +
# altair). Digest-only FROM (no tag): Railpack fails to detect a
# Dockerfile whose FROM carries both a tag and a digest, so the
# digest-only form is required for redeploys to keep building
# (proven 2026-11-05, TimeTagger).
#
# Why this wrapper exists: the stock image's CMD is
# `marimo edit --no-token`, i.e. UNAUTHENTICATED arbitrary Python
# execution for anyone who finds the URL. This wrapper never ships
# that: the entrypoint always sets a token password (the generated
# ADMIN_PASSWORD deploy-form field) via --token-password-file.
# The stock image also runs as appuser, which cannot write Railway's
# root-owned volume, so the wrapper runs as root.
#
# PORT: the entrypoint passes --port $PORT on every boot, so
# Railway's injected PORT is honored and never hardcoded.
#
# Persistence: the volume mounts at /data and is the notebook
# workspace (`marimo edit /data`). A welcome notebook is seeded on
# first boot, upstream tutorials are symlinked in, and HOME=/data
# keeps marimo's own config on the volume too.
#
# Healthcheck is "/health" — upstream's own probe, 200
# unauthenticated ({"status": "healthy"}). No Docker HEALTHCHECK:
# Railway's external healthcheckPath is the probe.

# marimo v0.26.1-sql
FROM ghcr.io/marimo-team/marimo@sha256:5a339839c02f6d440ac33e3371a411883b402bb8f1fafbe25315e15a35373f23

LABEL org.opencontainers.image.source="https://github.com/INAPP-Mobile/marimo"

USER root

ENV TZ=UTC \
    HOME=/data \
    MARIMO_SKIP_UPDATE_CHECK=1 \
    MARIMO_SERVER_SKIP_UPDATE_CHECK=1

COPY entrypoint.sh /railway-entrypoint.sh
COPY welcome.py /railway-welcome.py
RUN chmod +x /railway-entrypoint.sh

EXPOSE 8080

ENTRYPOINT ["/railway-entrypoint.sh"]
