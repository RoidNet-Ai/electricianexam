# Firestore `config/app_control` — proposed document content (NOT created)

Per instruction: do not create or edit shared Firestore docs yet. This is the
content to add for this app once approved. Shared collection: `config`, document
`app_control` in the `roidnet-ai` Firebase project. Package-keyed entry, per the
AppUpdateService resolution hierarchy.

```json
{
  "com.roidnet.sourdoughstarter": {
    "latest_version": "1.0.0",
    "min_version": "",
    "force_update": false,
    "store_url_android": "",
    "store_url_ios": "",
    "update_title_en": "Update available",
    "update_msg_en": "A new version of Electrician Exam Prep 2027 is available with improvements and fixes.",
    "update_title_ar": "تحديث متوفر",
    "update_msg_ar": "يتوفر إصدار جديد من اختبار الكهربائي 2027 مع تحسينات وإصلاحات.",
    "later_en": "Later",
    "update_en": "Update",
    "later_ar": "لاحقًا",
    "update_ar": "تحديث"
  }
}
```

Notes:
- `min_version` stays empty until a release needs a floor; `force_update: false`
  keeps the "Later" button visible (per the RoidNet update-logic rule).
- Store URLs fill in at publishing time; nothing is published yet.
