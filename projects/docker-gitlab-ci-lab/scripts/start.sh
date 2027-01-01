#!/usr/bin/env bash
set -euo pipefail

project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
minimum_bytes=$((8 * 1024 * 1024 * 1024))

if ! docker info >/dev/null 2>&1; then
  echo "Docker is not running or the current user cannot access it." >&2
  exit 1
fi

memory_bytes="$(docker info --format '{{.MemTotal}}')"
if (( memory_bytes < minimum_bytes )); then
  printf 'Not starting GitLab: Docker reports %.1f GiB; this lab requires at least 8 GiB configured.\n' \
    "$(awk -v bytes="$memory_bytes" 'BEGIN { print bytes / 1073741824 }')" >&2
  echo "Increase Docker Desktop memory, then retry. No image was pulled by this check." >&2
  exit 1
fi

cd "$project_dir"
docker compose up -d