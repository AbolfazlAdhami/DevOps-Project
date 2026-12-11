# Alertmanager Webhook Receiver

A small Flask service that accepts Prometheus Alertmanager webhook payloads, validates and appends each alert to date-partitioned JSONL files, and optionally forwards a short message to a Slack-compatible incoming webhook. Notification delivery is disabled unless configured.

## Run with Docker Compose

Requirements: Docker with the Compose plugin.

```bash
cp .env.example .env
docker compose up --build -d
curl http://localhost:5000/health
curl -X POST http://localhost:5000/webhook \
  -H 'Content-Type: application/json' \
  --data-binary @sample_payload.json
docker compose logs -f webhook
```

Alerts persist in the named `alert_data` volume under `/data/alerts`. To stop the service, run `docker compose down`; to also delete stored alerts, run `docker compose down -v`.

To enable notifications, set `NOTIFICATION_WEBHOOK_URL` in the local `.env` to a trusted Slack-compatible webhook URL. Treat it as a secret and do not commit `.env`. Without that setting, alerts are still stored and notification is logged as disabled.

## Run locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
export ALERT_STORAGE_DIR="$PWD/data/alerts"
python app.py
```

The service listens on `0.0.0.0:5000` by default. Change the port with `PORT`. `ALERT_STORAGE_DIR` controls the JSONL storage location. Maximum request size defaults to 1 MiB and can be changed with `MAX_CONTENT_LENGTH`.

## API

- `GET /health` — returns `{"status":"ok"}`.
- `POST /webhook` — expects a JSON object with a non-empty `alerts` array. Every alert needs string labels `team` and `severity`; `alertname` is optional. Invalid alerts are reported in the `errors` list; valid alerts are persisted.

Successful or partially successful requests return HTTP 200 with `processed`, `skipped`, `details`, and `errors`. If no alert can be stored, the request returns HTTP 400. A notification delivery problem is logged, but does not discard an already stored alert.

## Development checks

```bash
python3 -m py_compile app.py storage.py notifier.py
docker compose config
```

The JSON Lines files are append-only and organized by UTC receive date. Back up the volume if you need durable retention; this example does not implement rotation, authentication, or alert deduplication. Put it behind a trusted network or authenticated reverse proxy before exposing it publicly.