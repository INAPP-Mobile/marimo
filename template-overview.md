# Deploy and Host

[![Deploy on Railway](https://railway.app/button.svg)](https://railway.com/deploy/marimo-1?utm_campaign=marimo)

![marimo notebook UI](https://raw.githubusercontent.com/INAPP-Mobile/marimo/main/assets/marimo-screenshot.png)

marimo is a reactive Python notebook (24k+ GitHub stars, Apache-2.0): run a cell or move a slider and every dependent cell re-runs automatically, with no hidden state. Notebooks are pure Python files you can version with git, run as scripts, or deploy as apps — with built-in SQL, pandas, numpy, and altair included. One click deploys it as a single service with a generated token password and your notebooks on a persistent volume.

## About Hosting

This template wraps the official upstream image (`ghcr.io/marimo-team/marimo` v0.26.1-sql), pinned by digest. The stock image starts with `--no-token` — unauthenticated Python execution for anyone who finds the URL — so this wrapper always sets a token password instead, runs as root so it can write Railway's root-owned volume, and honors Railway's injected `$PORT` on every boot.

What gets deployed:

- **marimo** — single Python service, image pinned by digest, volume at `/data` (your notebook workspace)
- **One generated form field** — the token password (`ADMIN_PASSWORD`); the login page asks for it, and there is no unauthenticated mode
- **Data stack included** — the `-sql` image variant: marimo with SQL support, pandas, numpy, altair, and the language server
- **Seeded workspace** — a welcome notebook on first boot, plus the upstream tutorials linked into the workspace

Open your Railway domain, enter the generated `ADMIN_PASSWORD`, and start editing. Notebooks you create are saved as `.py` files on the volume and survive redeploys.

## Why Deploy

- **Reactive, reproducible notebooks** — dependent cells re-run in the right order; no stale outputs, no hidden kernel state, deterministic execution.
- **Notebooks are just Python** — diff them, review them, run them as scripts or scheduled jobs; no `.ipynb` JSON merge conflicts.
- **SQL and data built in** — query DuckDB, Postgres, and more from SQL cells, then chart the result with altair, all in one notebook.
- **Secure by default** — generated token password on every boot; the stock image's open `--no-token` mode never ships.
- **Pinned and verified** — digest-pinned image, e2e-tested on the real one-click install path (login, notebook create, cell execution, persistence).

## Common Use Cases

- **Data analysis** — explore datasets with pandas and SQL cells, with sliders and tables bound directly to Python variables.
- **ML experiments** — reproducible experiment notebooks that double as runnable scripts.
- **Internal dashboards** — deploy a notebook as an interactive app for your team.
- **Teaching Python** — the bundled tutorials plus a persistent workspace for students.

## Dependencies for

| Setting | Value |
| --- | --- |
| Runtime | Python 3.13 (official marimo `-sql` image) |
| Plan | Hobby or above; one service, one volume, roughly 300–500 MB RAM at idle, more while cells run |
| Port | Railway's injected `$PORT`, honored on every boot |
| Persistence | Volume `/data` — notebooks (`.py`), marimo config, seeded welcome notebook |
| Healthcheck | `GET /health` (upstream probe, unauthenticated) |
| Upstream | `marimo-team/marimo` v0.26.1, Apache-2.0 |

| Variable | Value | Notes |
| --- | --- | --- |
| `ADMIN_PASSWORD` | `${{secret(16)}}` | Token password for the notebook server. Generated once — keep it safe; anyone with it can run Python code on this service. |
| `MARIMO_SERVER_SKIP_UPDATE_CHECK` | `1` | Baked in; disables the update check. |
| `TZ` | `UTC` | Baked in; override if you want local timestamps in notebooks. |

Baked internals: workspace `/data`, `HOME=/data` so marimo config persists, token passed via `--token-password-file`, update checks off, tutorials symlinked from the image. Extra packages: install them from a notebook cell (`!pip install ...`) — they land in the container, not the volume, so re-install after a redeploy or bake them into a fork of this repo.

### Deployment Dependencies

- marimo source code and v0.26.1 release notes (marimo-team/marimo)
- Official container image and documentation (docs.marimo.io)
- A Railway volume for notebooks and config
