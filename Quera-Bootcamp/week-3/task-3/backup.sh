#!/bin/bash
# backup.sh: one custom-format dump of qbcw3_c_live, published in the lab backup folder.
# Runs as qbcw3c. Stdout on success: the absolute path of the new dump, nothing else.
set -euo pipefail

CONFIG=/opt/qbc14/week03/c/backup.env

die() { echo "backup.sh: $1" >&2; exit "${2:-1}"; }

# arguments
missing_db=0
if (( $# == 1 )) && [[ $1 == --test-missing-db ]]; then
  missing_db=1
elif (( $# != 0 )); then
  die "usage: backup.sh [--test-missing-db]" 2
fi

# configuration
unset PGHOST PGPORT PGUSER PGDATABASE BACKUP_DIR
[[ -r $CONFIG ]] || die "cannot read $CONFIG"
source "$CONFIG"
for name in PGHOST PGPORT PGUSER PGDATABASE BACKUP_DIR; do
  [[ -n ${!name:-} ]] || die "$name is empty in $CONFIG"
done
export PGHOST PGPORT PGUSER PGDATABASE
if (( missing_db )); then PGDATABASE=qbcw3_c_missing; fi

# temporary file, removed however the run ends
umask 077
tmp=""
trap 'if [[ -n $tmp ]]; then rm -f -- "$tmp"; fi' EXIT
tmp=$(mktemp "$BACKUP_DIR/.incoming.XXXXXX")

# dump
pg_dump --format=custom --file="$tmp" \
  || die "pg_dump of $PGDATABASE failed; no backup was published"

# publish: ln refuses to replace an existing file
final="$BACKUP_DIR/$PGDATABASE-$(date -u +%Y%m%dT%H%M%SZ)-${tmp##*.}.dump"
ln "$tmp" "$final" || die "cannot create $final"
echo "$final"
