"""Append-only JSON Lines storage for processed alerts."""

import json
import os
from pathlib import Path
from threading import Lock

_write_lock = Lock()


def store_alert(alert: dict) -> Path:
    """Append an alert to a date-partitioned JSONL file and return its path."""
    storage_dir = Path(os.environ.get("ALERT_STORAGE_DIR", "/data/alerts"))
    storage_dir.mkdir(parents=True, exist_ok=True)
    received_at = alert["received_at"]
    day = received_at[:10]
    path = storage_dir / f"alerts-{day}.jsonl"
    line = json.dumps(alert, ensure_ascii=False, separators=(",", ":"))

    # One process handles webhook requests. The lock prevents interleaved writes
    # if multiple Flask request threads append at once.
    with _write_lock:
        with path.open("a", encoding="utf-8") as output:
            output.write(line + "\n")
            output.flush()
            os.fsync(output.fileno())
    return path