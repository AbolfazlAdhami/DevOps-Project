# گزارش حادثهٔ اجرای staging


## علامت‌ها

$ cat evidence/failure-config.txt
level=ERROR type=PermissionError detail=Permission denied: /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json
exit=1
$ cat evidence/failure-state.txt
level=ERROR type=PermissionError detail=Permission denied: /var/tmp/qbc14-w1-c.cMHofWm4/state/report.json
exit=1

## علت

$ cat evidence/before.txt
uid=999(qbc14w1run) gid=988(qbc14w1run) groups=988(qbc14w1run)
uid=997(qbc14w1other) gid=987(qbc14w1other) groups=987(qbc14w1other)
750 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/config
600 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json
750 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/state
644 root root /var/tmp/qbc14-w1-c.cMHofWm4/queue_report.py
$ cat evidence/after.txt
750 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/config
640 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json
770 root qbc14w1run /var/tmp/qbc14-w1-c.cMHofWm4/state
644 root root /var/tmp/qbc14-w1-c.cMHofWm4/queue_report.py

## تعمیر

$ sudo chmod 640 /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json   # 600 -> 640
$ sudo chmod 770 /var/tmp/qbc14-w1-c.cMHofWm4/state   # 750 -> 770

## بررسی

$ cat evidence/success.txt
uid=999(qbc14w1run) gid=988(qbc14w1run) groups=988(qbc14w1run)
REPORT_WRITTEN processed=6 flagged=2
REPORT_WRITTEN processed=3 flagged=2
$ second run: --input jobs-next.csv --output report-next.json (threshold 30 minutes)
$ cat report-next.json
{
  "environment": "staging",
  "processed": 3,
  "flagged_ids": [
    "J07",
    "J09"
  ]
}
$ cat evidence/access-checks.txt
qbc14w1run sudo -u qbc14w1run -- test -r /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json allowed
qbc14w1run sudo -u qbc14w1run -- test -w /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json denied
qbc14w1run sudo -u qbc14w1run -- test -w /var/tmp/qbc14-w1-c.cMHofWm4/queue_report.py denied
qbc14w1run sudo -u qbc14w1run -- test -w /var/tmp/qbc14-w1-c.cMHofWm4/state allowed
qbc14w1other sudo -u qbc14w1other -- test -r /var/tmp/qbc14-w1-c.cMHofWm4/config/settings.json denied
qbc14w1other sudo -u qbc14w1other -- test -r /var/tmp/qbc14-w1-c.cMHofWm4/state/report.json denied
qbc14w1other sudo -u qbc14w1other -- test -w /var/tmp/qbc14-w1-c.cMHofWm4/state denied
