# Operations report

## Startup probe
$ cat evidence/startup.txt
exit=1
The probe worker did not reach READY: the events file fixtures/missing.events does not exist, so it exited with FileNotFoundError before logging READY.
$ cat logs/probe.stderr
level=ERROR type=FileNotFoundError detail=No such file or directory: fixtures/missing.events

## Running blue and green
blue=2219 green=2220  (PIDs captured with $! right after each background command)
$ cat logs/blue.stdout
worker=blue level=INFO code=START
worker=blue level=INFO code=READY
worker=blue level=INFO code=STOPPED
$ cat logs/green.stdout
worker=green level=INFO code=START
worker=green level=INFO code=READY
worker=green level=INFO code=STOPPED

## System resources
$ cat evidence/processes.txt
    PID    PPID USER     STAT %CPU   RSS COMMAND
   2219    1915 ubuntu   S     1.1 12308 python3 -u queue_report.py watch --name blue --events fixtures/blue.events
   2220    1915 ubuntu   S     0.9 12348 python3 -u queue_report.py watch --name green --events fixtures/green.events
$ cat evidence/resources.txt
               total        used        free      shared  buff/cache   available
Mem:            1955         231        1544           1         262        1723
Swap:              0           0           0
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        11G  2.3G  8.3G  22% /
Result: each worker uses about 12 MB RSS, while available memory is about 1.7 GB.
Limit: RSS is one process, available is the whole system, and one snapshot shows no trend.

## Log pipeline
$ cat summarize.sh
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
$ bash summarize.sh logs/blue.stderr
3	INPUT
2	CONFIG
1	PERMISSION

## Shutdown order
$ kill -TERM "$blue"; wait "$blue"
$ cat evidence/recovery.txt
== evidence 1: blue stopped cleanly ==
blue_pid=2219 worker=blue level=INFO code=STOPPED
== evidence 2: no process with the old blue PID (no rows below) ==
== evidence 3: green is still alive with its own PID and --name green ==
    PID    PPID USER     STAT COMMAND
   2220    1915 ubuntu   S    python3 -u queue_report.py watch --name green --events fixtures/green.events
$ kill -TERM "$green"; wait "$green"
worker=green level=INFO code=STOPPED
Order: SIGTERM only to blue, wait, record evidence (RSS and available were captured before), then SIGTERM to green.
