# یادداشت ریلیز Queue Report

## ساخت و بررسی ریلیز

دستورها به ترتیب (از پوشهٔ تحویل `~/hw01-a`، با `SRC` برابر پوشهٔ پروژهٔ اولیه):

```bash
STG=$(mktemp -d)
mkdir -p "$STG/app" "$STG/data" "$STG/config"
cp "$SRC/queue_report.py" "$STG/app/"
cp "$SRC/fixtures/jobs.csv" "$STG/data/"
cp "$SRC"/fixtures/{development,staging,production}.json "$STG/config/"
tar -czf release.tar.gz -C "$STG" app config data
sha256sum release.tar.gz > release.sha256
sha256sum -c release.sha256
tar -tzf release.tar.gz > evidence/archive.txt
```

نتیجه: `release.tar.gz: OK`. آرشیو فقط پنج فایل دارد (`app/queue_report.py`، `config/development.json`، `config/staging.json`، `config/production.json`، `data/jobs.csv`) و مسیرها مستقیم از `app/` و `config/` و `data/` شروع می‌شوند. آرشیو فقط یک بار ساخته شد و بعد از آن دست نخورد.

## اجرا در سه محیط

آرشیو در پوشهٔ تازه باز شد و اپ از داخل آن برای هر محیط اجرا شد:

```bash
mkdir ~/run-release
tar -xzf ~/hw01-a/release.tar.gz -C ~/run-release
cd ~/run-release
for env in development staging production; do
  python3 app/queue_report.py report --config config/$env.json \
    --input data/jobs.csv --output ~/hw01-a/results/$env.json
done
```

جاب‌های علامت‌خورده:

- development (آستانه ۱۵ دقیقه): J03، J04، J05، J06
- staging (آستانه ۳۰ دقیقه): J04، J05
- production (آستانه ۴۵ دقیقه): J05

در هر سه محیط شش جاب پردازش شد. J05 با ۴۵ دقیقه انتظار، چون برابر آستانه است، در production هم علامت می‌خورد.

## تست تغییر کانفیگ staging

کانفیگ پیشنهادی `candidate-staging.json` آستانهٔ staging را از **۳۰ دقیقه به ۴۵ دقیقه** می‌برد. با آستانهٔ ۴۵ فقط J05 علامت می‌خورد و **J04** (۳۱ دقیقه انتظار) دیگر علامت نمی‌خورد. چون J04 باید در staging دیده شود، کانفیگ پیشنهادی را رد کردیم.

دستورها (فقط در پوشهٔ بازشده، بدون دست زدن به آرشیو):

```bash
cd ~/run-release
cp config/staging.json config/staging.json.approved
cp "$SRC/fixtures/candidate-staging.json" config/staging.json
python3 app/queue_report.py report --config config/staging.json \
  --input data/jobs.csv --output ~/hw01-a/results/candidate-staging.json
# نتیجه: ["J05"]

cp config/staging.json.approved config/staging.json
python3 app/queue_report.py report --config config/staging.json \
  --input data/jobs.csv --output ~/hw01-a/results/restored-staging.json
cmp ~/hw01-a/results/staging.json ~/hw01-a/results/restored-staging.json && echo SAME
```

بعد از برگرداندن بکاپ، نتیجه دوباره `["J04","J05"]` شد و `cmp` فایل `restored-staging.json` را با `staging.json` یکی نشان داد (`SAME`).

## برنامهٔ رول‌بک در production

اگر بررسی production بعد از ریلیز شکست بخورد، به همان آرتیفکت تأییدشده یعنی **`release.tar.gz`** برمی‌گردیم. اول با `sha256sum -c release.sha256` سالم بودنش را تأیید می‌کنیم و بعد آن را دوباره در پوشهٔ تازه باز و اجرا می‌کنیم. این آرشیو کانفیگ تأییدشدهٔ production با آستانهٔ ۴۵ دقیقه را دارد و تغییر نکرده است.
