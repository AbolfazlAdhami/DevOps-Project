# یادداشت‌های تمرین B

## چرا سرویس بار اول بالا نیامد و از کدام خط‌های لاگ متوجه شدید؟
مسیر `EnvironmentFile` اشتباه بود: `/opt/qbc14/week03/b/config/app.env` به‌جای `/opt/qbc14/week03/b/app.env` (خروجی `diff`). در `journalctl` خط `Failed to load environment files: No such file or directory` نشان داد خطا قبل از اجرای پایتون رخ داده است.

## بعد از کرش، چرا هم باید تغییر PID را چک کنید و هم جواب HTTP را؟
تغییر `MainPID` از 6268 به 6306 و `NRestarts` از 0 به 1 نشان می‌دهد systemd پروسهٔ جدیدی اجرا کرده، ولی ثابت نمی‌کند برنامه درست کار می‌کند. پاسخ `/health` با `status` و `database` برابر `ok` نشان می‌دهد برنامه دوباره جواب می‌دهد و به دیتابیس وصل است.
