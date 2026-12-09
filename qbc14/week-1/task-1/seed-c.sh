#!/usr/bin/env bash
set -euo pipefail

if [[ $EUID != 0 || ${1:-} != --disposable-lab || $# != 1 ]]; then
    printf 'Run via sudo with --disposable-lab inside the course Linux guest.\n' >&2
    exit 1
fi

source_dir=$(cd -- "$(dirname -- "$0")" && pwd)
for account in qbc14w1run qbc14w1other; do
    if getent passwd "$account" >/dev/null || getent group "$account" >/dev/null; then
        printf 'Lab identity %s already exists. Restore a clean lab before reseeding.\n' "$account" >&2
        exit 1
    fi
done

# Both accounts receive their own primary group and have no interactive login.
for account in qbc14w1run qbc14w1other; do
    useradd --system --user-group --no-create-home --shell /usr/sbin/nologin "$account"
done

lab=$(mktemp -d /var/tmp/qbc14-w1-c.XXXXXXXX)
chmod 755 "$lab"
install -d -o root -g qbc14w1run -m 0750 "$lab/config" "$lab/state"
install -o root -g root -m 0644 "$source_dir/queue_report.py" "$lab/queue_report.py"
install -o root -g root -m 0644 "$source_dir/fixtures/jobs.csv" "$lab/jobs.csv"
install -o root -g root -m 0644 "$source_dir/fixtures/jobs-next.csv" "$lab/jobs-next.csv"
install -o root -g qbc14w1run -m 0600 "$source_dir/fixtures/staging.json" "$lab/config/settings.json"
printf '%s\n' "$lab"
