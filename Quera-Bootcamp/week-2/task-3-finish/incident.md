# گزارش حادثهٔ HTTPS در Queue Report

## مسیر درخواست

DNS نام `queue.week2.test` را به `192.0.2.10` تبدیل می‌کند. کلاینت با TCP به پورت `443` وصل می‌شود. TLS سرتیفیکیت و نام سرور را با CA لب تأیید می‌کند. Nginx درخواست را دریافت و به اپ روی `127.0.0.1:8000` پراکسی می‌کند. اپ پاسخ را می‌سازد.

## علامت

درخواست `https://queue.week2.test/report` پاسخ `HTTP/1.1 502 Bad Gateway` گرفت. هدر `Server: nginx/1.24.0 (Ubuntu)` و خط ثبت‌شده در لاگ خطا نشان می‌دهد درخواست به Nginx رسیده است. پس DNS، TCP و TLS سالم بوده‌اند.

## علت

لاگ خطای Nginx:

    connect() failed (111: Connection refused) while connecting to upstream, upstream: "http://127.0.0.1:8001/report"

خروجی `ss` نشان می‌دهد اپ روی `127.0.0.1:8000` گوش می‌دهد و روی `8001` لیسنری نیست. تست مستقیم `http://127.0.0.1:8000/health` پاسخ `{"status": "ok"}` داد. پس مقصد upstream اشتباه بوده است.

## تعمیر و بررسی

مقدار `proxy_pass` از `http://127.0.0.1:8001` به `http://127.0.0.1:8000` تغییر کرد.

    sudo ip netns exec qbcw2-server nginx -t -c "$PWD/nginx.conf"
    sudo ip netns exec qbcw2-server nginx -s reload -c "$PWD/nginx.conf"
    sudo ip netns exec qbcw2-client curl --noproxy '*' -sS -i --cacert /run/qbc14-week02/ca.crt https://queue.week2.test/health

پاسخ `/health` برابر `200 OK` است و کلاینت نمی‌تواند مستقیم به `192.0.2.10:8000` وصل شود.
