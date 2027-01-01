"""Queue Report for the Week 4 container lab."""

import json
import os
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

VERSION = "w4.1"
DEMO_JOBS = [("J01", "done"), ("J02", "done"), ("J03", "done"),
             ("J04", "flagged"), ("J05", "flagged"), ("J06", "done")]


def database_config():
    host = os.environ.get("PGHOST", "")
    database = os.environ.get("PGDATABASE", "")
    user = os.environ.get("PGUSER", "")
    secret = os.environ.get("DB_PASSWORD_FILE", "")
    if not all((host, database, user, secret)):
        raise ValueError("set PGHOST, PGDATABASE, PGUSER and DB_PASSWORD_FILE")
    password = Path(secret).read_text(encoding="utf-8").strip()
    if not password:
        raise ValueError("database password file is empty")
    return dict(host=host, port=int(os.environ.get("PGPORT", "5432")), dbname=database, user=user,
                password=password, connect_timeout=2, options="-c statement_timeout=2000")


def read_jobs(mode):
    if mode == "demo":
        return DEMO_JOBS

    import psycopg

    try:
        with psycopg.connect(**database_config()) as connection:
            return connection.execute("SELECT id, status FROM jobs ORDER BY id").fetchall()
    except psycopg.Error as exc:
        raise OSError(type(exc).__name__) from exc


class Handler(BaseHTTPRequestHandler):
    def reply(self, status, payload):
        body = (json.dumps(payload, separators=(",", ":")) + "\n").encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        mode = os.environ.get("APP_MODE", "demo")
        if self.path == "/version":
            return self.reply(200, {"version": VERSION})
        if self.path not in ("/health", "/report"):
            return self.reply(404, {"error": "not found"})

        try:
            jobs = read_jobs(mode)
        except (OSError, ValueError) as exc:
            host = os.environ.get("PGHOST", "")
            fault = exc.args[0] if isinstance(
                exc, OSError) and exc.__cause__ else type(exc).__name__
            print(
                f"database unavailable: {fault} at PGHOST={host}", file=sys.stderr, flush=True)
            return self.reply(503, {"status": "error", "reason": "database_unavailable"})

        if self.path == "/health":
            return self.reply(200, {"status": "ok", "mode": mode})
        return self.reply(200, {
            "environment": os.environ.get("APP_ENV", "lab"),
            "processed": len(jobs),
            "flagged_ids": sorted(job_id for job_id, status in jobs if status == "flagged"),
        })


if __name__ == "__main__":
    mode = os.environ.get("APP_MODE", "demo")
    if mode not in ("demo", "postgres"):
        raise SystemExit("APP_MODE must be demo or postgres")
    print(f"Queue Report {VERSION} on port 8080, mode={mode}", flush=True)
    ThreadingHTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
