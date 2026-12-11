# یادداشت‌های ورکشاپ

## محیط کار

Ubuntu: Ubuntu 24.04.5 LTS
Architecture: aarch64
Working directory: /home/ubuntu/qbc14-week1

## گزارش ناموفق

Original error:
level=ERROR type=FileNotFoundError detail=No such file or directory: field-results/report.json

Exit code:
exit=1

Repair command:
mkdir field-results

Successful report:
REPORT_WRITTEN processed=6 flagged=1

Final JSON:
{
"environment": "workshop",
"processed": 6,
"flagged_ids": [
"J05"
]
}

## ورکر workshop

[1] 23607
worker=workshop level=INFO code=READY
PID PPID USER STAT COMMAND
23607 23522 ubuntu S python3 -u queue_report.py watch --name workshop --events fixtures/workshop.events
[1]+ Done python3 -u queue_report.py watch --name workshop --events fixtures/workshop.events > workshop.stdout 2> workshop.stderr
worker=workshop level=INFO code=STOPPED
116 workshop.stdout
120 workshop.stderr
236 total

## پایپلاین خطاها

Error counts from workshop.stderr:

      1 CAPACITY
      2 INPUT

## قبل از ریلیز

Before releasing, I run the report using sample data and inspect the JSON output to ensure that the number of processed jobs and the flagged IDs are correct.

قبل از انتشار، گزارش را روی داده‌های نمونه اجرا می‌کنم و خروجی JSON را بررسی می‌کنم تا مطمئن شوم تعداد پردازش‌ها و شناسه‌های علامت‌خورده صحیح هستند.

**Stop Condition | شرط توقف:**

If the report execution fails or the JSON output does not match the expected results, I stop the release.

اگر اجرای گزارش ناموفق باشد یا خروجی JSON با نتیجه مورد انتظار مطابقت نداشته باشد، انتشار را متوقف می‌کنم.
