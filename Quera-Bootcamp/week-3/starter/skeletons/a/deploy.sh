#!/bin/bash
# deploy.sh: make one tagged release of Queue Report current, only after it passed the probe.
# Exercise A of QBC14 DevOps week 3.
#
#   sudo bash ./deploy.sh v1.1.0
#
# Exit 0 when current points to the requested, probed release. Any other outcome: a nonzero exit,
# the reason on stderr, and current exactly as it was. The paths below are fixed by the lab.

A_ROOT=/opt/qbc14/week03/a
REPO=$A_ROOT/repo
RELEASES=$A_ROOT/releases
CURRENT=$A_ROOT/current
CONFIG=$A_ROOT/app.env
LABCTL=/opt/qbc14/week03/tools/labctl

# TODO input: exactly one argument of the form vMAJOR.MINOR.PATCH, such as v1.1.0. Reject
# everything else (no argument, two arguments, v1.1, ../v1.1.0, -rf) before using it anywhere.

# TODO checks: stop before changing anything if $CONFIG or $REPO is missing, if $LABCTL is not
# executable, or if a command this script needs (git, tar, ...) cannot be found.

# TODO tag: resolve the tag, and only a tag, to its commit:
#   git -C "$REPO" rev-parse --verify --quiet "refs/tags/$tag^{commit}"

# TODO staging: export that commit into a new folder inside $A_ROOT that only this run uses, and
# remove that folder however the run ends. Export with:
#   git -C "$REPO" archive --format=tar "$commit" | tar -x -C "$stage"

# TODO probe: run the candidate once with the lab helper.
#
#   "$LABCTL" probe-release a ABSOLUTE_RELEASE_DIRECTORY EXPECTED_TAG
#
# It starts the release as qbcw3a with $CONFIG on 127.0.0.1:18341, checks /health (status and
# database ok), /version (must equal EXPECTED_TAG) and /report (must match the database), then stops
# it. Exit 0: every check passed. 1: the release failed (reason on stderr). 2: bad arguments.
#
#   probe-release: /opt/qbc14/week03/a/.staging.k3Rq, expecting v1.1.0
#   health   200 {"status":"ok","version":"v1.1.0","environment":"staging","database":"ok"}
#   version  v1.1.0
#   report   {"environment":"staging","processed":6,"flagged_ids":["J04","J05"]}
#   result   ok
#
#   probe-release: /opt/qbc14/week03/a/.staging.P0aZ, expecting v1.2.0
#   health   503 {"status":"error","version":"v1.2.0","environment":"staging","database":"error: relation \"job_attempts\" does not exist"}
#   result   FAIL
#   probe-release: health check failed (503): error: relation "job_attempts" does not exist

# TODO publish: put the probed files at $RELEASES/$tag. A folder that is already there may be reused
# only if its files are exactly the files of the tag; if it differs, stop and change nothing.

# TODO switch: point $CURRENT at releases/$tag in one atomic step.

echo "deploy.sh: not implemented yet" >&2
exit 1
