"""Provided application for the Week 1 Linux exercises."""

import argparse
import csv
import json
import signal
import sys
import time
from pathlib import Path


def report(config_path, input_path, output_path):
    settings = json.loads(config_path.read_text(encoding="utf-8"))
    with input_path.open(encoding="utf-8", newline="") as source:
        rows = list(csv.DictReader(source))
    flagged = [
        row["job_id"] for row in rows if int(row["age_minutes"]) >= settings["threshold_minutes"]
    ]
    result = {
        "environment": settings["environment"],
        "processed": len(rows),
        "flagged_ids": flagged,
    }
    output_path.write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(f"REPORT_WRITTEN processed={len(rows)} flagged={len(flagged)}", flush=True)


def watch(name, events_path):
    stopping = False

    def stop(signum, frame):
        nonlocal stopping
        stopping = True

    signal.signal(signal.SIGTERM, stop)
    for line in events_path.read_text(encoding="utf-8").splitlines():
        level, code = line.split()
        stream = sys.stderr if level == "ERROR" else sys.stdout
        print(f"worker={name} level={level} code={code}", file=stream, flush=True)
    print(f"worker={name} level=INFO code=READY", flush=True)
    while not stopping:
        time.sleep(0.2)
    print(f"worker={name} level=INFO code=STOPPED", flush=True)


def main():
    parser = argparse.ArgumentParser()
    modes = parser.add_subparsers(dest="mode", required=True)
    batch = modes.add_parser("report")
    for argument in ("config", "input", "output"):
        batch.add_argument(f"--{argument}", type=Path, required=True)
    worker = modes.add_parser("watch")
    worker.add_argument("--name", required=True)
    worker.add_argument("--events", type=Path, required=True)
    args = parser.parse_args()
    try:
        if args.mode == "report":
            report(args.config, args.input, args.output)
        else:
            watch(args.name, args.events)
    except (OSError, ValueError, KeyError) as error:
        if isinstance(error, OSError):
            detail = f"{error.strerror}: {error.filename}"
        else:
            detail = str(error)
        print(f"level=ERROR type={type(error).__name__} detail={detail}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
