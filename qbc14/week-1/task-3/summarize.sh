#!/usr/bin/env bash
# Usage: bash summarize.sh PATH_TO_LOG
log="$1"

grep -E '(^|[[:space:]])level=ERROR([[:space:]]|$)' -- "$log" \
  | grep -oE '(^|[[:space:]])code=[^[:space:]]+' \
  | sed -E 's/^[[:space:]]*code=//' \
  | LC_ALL=C sort \
  | LC_ALL=C uniq -c \
  | awk '{print $1 "\t" $2}' \
  | LC_ALL=C sort -t "$(printf '\t')" -k1,1nr -k2,2
exit 0
