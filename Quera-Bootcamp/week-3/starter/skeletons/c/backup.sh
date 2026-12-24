#!/bin/bash
# backup.sh: one custom-format dump of qbcw3_c_live, published in the lab backup folder.
# Exercise C of QBC14 DevOps week 3. Runs as qbcw3c: from cron, from labctl minimal-env, or with
#   sudo -u qbcw3c /opt/qbc14/week03/c/bin/backup.sh
#
#   backup.sh                    normal run; takes no arguments
#   backup.sh --test-missing-db  the same run against the database qbcw3_c_missing, which must fail
#
# On success stdout has one line, the absolute path of the new dump, and the exit code is 0. On
# failure: a nonzero exit, the reason on stderr, and no new file that looks like a finished dump.

CONFIG=/opt/qbc14/week03/c/backup.env

# TODO arguments: no argument, or exactly --test-missing-db. Anything else: a message on stderr and
# a nonzero exit.

# TODO configuration: load $CONFIG. It sets PGHOST, PGPORT, PGUSER, PGDATABASE and BACKUP_DIR. Stop
# if one of them is empty, export the four PG* variables for pg_dump, and with --test-missing-db
# change only PGDATABASE, to qbcw3_c_missing.

# TODO temporary file: with umask 077, create a new temporary file inside "$BACKUP_DIR" whose name
# does not end in .dump, and remove it however the run ends:
#   mktemp "$BACKUP_DIR/.incoming.XXXXXX"

# TODO dump: write the dump into the temporary file, and stop with a nonzero exit if it fails:
#   pg_dump --format=custom --file="$tmp"
# pg_dump takes the database and the connection from the exported PG* variables.

# TODO publish: give the finished file a new name that ends in .dump and never replaces an
# existing file (for example the UTC time plus something unique), then print its absolute path.

echo "backup.sh: not implemented yet" >&2
exit 1
