# گزارش تست ایمیج

```json
{
  "original": {
    "health": { "status": "ok", "mode": "demo" },
    "version": { "version": "w4.1" },
    "uid": 10001
  },
  "updated": {
    "health": { "status": "ok", "mode": "demo" },
    "version": { "version": "w4.2" },
    "uid": 10001
  }
}
```

## تست فایل محلی

‍‍‍

```
 => ERROR [2/2] COPY local/example.log /context-probe.log                                                                                                               0.0s
------
 > [2/2] COPY local/example.log /context-probe.log:
------

 1 warning found (use docker --debug to expand):
 - CopyIgnoredFile: Attempting to Copy file "local/example.log" that is excluded by .dockerignore (line 2)
Dockerfile:2
--------------------
   1 |     FROM ghcr.io/qregistry/standard/python:3.12-slim
   2 | >>> COPY local/example.log /context-probe.log
   3 |
--------------------
ERROR: failed to build: failed to solve: failed to compute cache key: failed to calculate checksum of ref fhxz3rnk9wm6ycsg20qbh0em2::usf55wsa074iyrwfddztxveam: "/local/example.log": not found

```

## لاگ بیلد دوم

```
#0 building with "desktop-linux" instance using docker driver

#1 [internal] load build definition from Dockerfile
#1 transferring dockerfile: 274B done
#1 DONE 0.0s

#2 [internal] load metadata for ghcr.io/qregistry/standard/python:3.12-slim
#2 DONE 0.1s

#3 [internal] load .dockerignore
#3 transferring context: 46B done
#3 DONE 0.0s

#4 [1/5] FROM ghcr.io/qregistry/standard/python:3.12-slim@sha256:82aac1f9c1b124dca2c0a29c33af8fd868a6802604565a34690f72c2daa9c8be
#4 resolve ghcr.io/qregistry/standard/python:3.12-slim@sha256:82aac1f9c1b124dca2c0a29c33af8fd868a6802604565a34690f72c2daa9c8be done
#4 DONE 0.0s

#5 [internal] load build context
#5 transferring context: 3.21kB done
#5 DONE 0.0s

#6 [2/5] WORKDIR /app
#6 CACHED

#7 [3/5] COPY requirements.txt .
#7 CACHED

#8 [4/5] RUN pip install --no-cache-dir -r requirements.txt
#8 CACHED

#9 [5/5] COPY app.next.py ./app.py
#9 DONE 0.0s

#10 exporting to image
#10 exporting layers 0.0s done
#10 exporting manifest sha256:88c3f3f04e979ddb155a695723820057e3b55feb5b676b1ad17c5b259d823ef7 done
#10 exporting config sha256:15b62aecdb59c7f47dab6491c1a4759e64ccefb72d51b4b78707c6b3815da8b9 done
#10 exporting attestation manifest sha256:168404ab5f82b198e9fa538cb1b93e0903e926b2ba63c4ee6e78d3eeca42e1d9 done
#10 exporting manifest list sha256:522669271bfb2c05b75b4ed6508ab12257e61400ddd39b07586af813485b4711 done
#10 naming to docker.io/qbc14/queue-report:w4-updated done
#10 DONE 0.0s



```

## توضیح

**بین دو بیلد کدوم فایل عوض شد و کدوما ثابت موندن؟**
فقط کد برنامه عوض شد. تو بیلد دوم به‌جای app.py از app.next.py استفاده کردم که تنها فرقش ورژن w4.2 بود. فایل requirements.txt و Dockerfile و خود app.py دست نخوردن.

**تا موقع نصب پکیج‌ها، داکر کدوم فایل‌ها رو کپی کرده بود؟**
فقط requirements.txt رو. کد برنامه بعد از نصب پکیج‌ها کپی می‌شه.

**داکر پکیج‌ها رو دوباره نصب کرد یا از کش برداشت؟ چرا؟**
از کش برداشت و دوباره نصب نکرد. چون تا اون مرحله هیچ‌چیزی عوض نشده بود، داکر همون نتیجهٔ قبلی رو استفاده کرد. تغییر کد فقط روی مرحلهٔ کپی برنامه و بعدش اثر گذاشت.
