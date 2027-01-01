#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-}" in
  q1|q2) file="$1/evidence.md" ;;
  q3) file="$1/comparison.md" ;;
  *) echo "Usage: bash check-report.sh q1|q2|q3" >&2; exit 2 ;;
esac
docker run --rm --pull=never --network none -i ghcr.io/qregistry/standard/python:3.12-slim python -c '
import json, re, sys
raw = sys.stdin.buffer.read().decode("utf-8-sig").replace("\r\n", "\n")
blocks = re.findall(r"(?ms)^```json[ \t]*\n(.*?)^```[ \t]*$", raw)
if len(blocks) != 1:
    sys.exit("Keep exactly one JSON block.")
try:
    data = json.loads(blocks[0])
except ValueError as exc:
    sys.exit(str(exc))
if not isinstance(data, dict):
    sys.exit("Expected a JSON object.")
print("JSON OK")
' < "$file"
