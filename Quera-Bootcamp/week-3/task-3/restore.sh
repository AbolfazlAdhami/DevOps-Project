#!/bin/bash
# restore.sh: restore one backup of qbcw3_c_live into the separate database qbcw3_c_restore.
# Runs as qbcw3c.
set -euo pipefail

CONFIG=/opt/qbc14/week03/c/backup.env
TARGET=qbcw3_c_restore

die() { echo "restore.sh: $1" >&2; exit "${2:-1}"; }

# arguments
(( $# == 1 )) || die "usage: restore.sh /path/to/NAME.dump" 2
archive=$1
[[ -f $archive && -r $archive ]] || die "$archive is not a readable file"

# configuration: PGDATABASE (the live database) is deliberately not exported
unset PGHOST PGPORT PGUSER PGDATABASE
[[ -r $CONFIG ]] || die "cannot read $CONFIG"
source "$CONFIG"
for name in PGHOST PGPORT PGUSER; do
  [[ -n ${!name:-} ]] || die "$name is empty in $CONFIG"
done
export PGHOST PGPORT PGUSER
unset PGDATABASE

# empty target only
count=$(psql -X -A -t -d "$TARGET" -c "SELECT count(*) FROM pg_catalog.pg_tables WHERE schemaname = 'public'") \
  || die "cannot query $TARGET"
[[ $count == 0 ]] || die "$TARGET already has $count tables; empty it first"

# restore
pg_restore --exit-on-error --no-owner --no-privileges --dbname="$TARGET" "$archive" \
  || die "pg_restore failed"
echo "restore.sh: restored $archive into $TARGET" >&2
