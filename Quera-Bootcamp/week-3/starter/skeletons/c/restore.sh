#!/bin/bash
# restore.sh: restore one backup of qbcw3_c_live into the separate database qbcw3_c_restore.
# Exercise C of QBC14 DevOps week 3. Runs as qbcw3c:
#   sudo -u qbcw3c /opt/qbc14/week03/c/bin/restore.sh /opt/qbc14/week03/c/backups/NAME.dump
#
# The target is always qbcw3_c_restore. It must exist and be empty; to empty it again before a
# retry: sudo ./labctl prepare-restore c --discard-restore

CONFIG=/opt/qbc14/week03/c/backup.env
TARGET=qbcw3_c_restore

# TODO arguments: exactly one argument, the path of an existing, readable backup file. Anything
# else: a message on stderr and a nonzero exit.

# TODO configuration: load $CONFIG for PGHOST, PGPORT and PGUSER and export them. Its PGDATABASE is
# the live database: never restore into it.

# TODO empty target: stop if $TARGET already has tables. This query prints how many it has:
#   psql -X -A -t -d "$TARGET" -c "SELECT count(*) FROM pg_catalog.pg_tables WHERE schemaname = 'public'"

# TODO restore: restore the archive into $TARGET and exit nonzero if pg_restore fails:
#   pg_restore --exit-on-error --no-owner --no-privileges --dbname="$TARGET" "$archive"

echo "restore.sh: not implemented yet" >&2
exit 1
