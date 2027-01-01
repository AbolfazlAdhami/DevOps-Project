# گزارش تست دیتابیس

```json
{
  "health": {
    "status": "ok",
    "mode": "postgres"
  },
  "initial": {
    "environment": "lab",
    "processed": 6,
    "flagged_ids": [
      "J04",
      "J05"
    ]
  },
  "before": {
    "environment": "lab",
    "processed": 7,
    "flagged_ids": [
      "J04",
      "J05",
      "W4-PERSIST"
    ]
  },
  "id_before": "369fd00fb3cbce4f9c80d69b4af64ec7da6d3be2d4f7a4a8da3ecbeecd64af2e",
  "id_after": "f7551a55b6447023e333e76f85c7fc261f4d736ddbc82f8775ee3a5aa996d33e",
  "after": {
    "environment": "lab",
    "processed": 7,
    "flagged_ids": [
      "J04",
      "J05",
      "W4-PERSIST"
    ]
  }
}
```

## توضیح

برنامه با اسم db به دیتابیس وصل می‌شه چون تو شبکهٔ کامپوز این اسمِ سرویس دیتابیسه، ولی اگه localhost بذاریم به خودِ کانتینر app وصل می‌شه، نه دیتابیس.
