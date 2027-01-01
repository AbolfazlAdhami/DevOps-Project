# مقایسهٔ دو ایمیج

```json
{
  "baseline": {
    "health": {
      "status": "ok",
      "mode": "demo"
    },
    "version": {
      "version": "w4.1"
    },
    "uid": 10001,
    "platform": "linux/amd64",
    "size": 226077630
  },
  "runtime": {
    "health": {
      "status": "ok",
      "mode": "demo"
    },
    "version": {
      "version": "w4.1"
    },
    "uid": 10001,
    "platform": "linux/amd64",
    "size": 210824185
  },
  "installed_app": "/usr/local/lib/python3.12/site-packages/app.py",
  "wheel": "None",
  "saved_bytes": 15253445
}
```

## توضیح

تو ایمیج نهایی دیگه ابزارهای ساخت (setuptools و wheel که خودمون نصب کرده بودیم)، پوشهٔ سورس /src و فایل whl. نیست. برنامه هنوز اجرا می‌شه چون خودش از روی whl تو site-packages نصب شده و psycopg و بقیهٔ وابستگی‌ها هم هستن؛ ابزارهای ساخت فقط موقع بیلد لازم بودن، نه موقع اجرا.
