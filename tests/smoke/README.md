# TADAOL v5.0 - Smoke Test Suite

## التشغيل السريع

```bash
powershell -ExecutionPolicy Bypass -File ./tests/smoke/smoke-test.ps1
```

## الوصف

حزمة اختبار تلقائية شاملة تغطي جميع الوظائف الحيوية في نظام TADAOL v5.0.

## المتطلبات

- TADAOL API يعمل على http://localhost:7002
- PowerShell 5.1 أو أحدث
- صلاحيات التنفيذ للسكربت

## النتائج المتوقعة

- **7 مسارات** يجب أن تعود بـ 200/201 OK
- **4 مسارات محمية** يجب أن تعود بـ 401 Unauthorized (متوقع وصحيح)

## الخيارات

```powershell
# تغيير الـ Base URL
./tests/smoke/smoke-test.ps1 -BaseUrl "http://localhost:8080"

# تفعيل الـ Verbose mode
./tests/smoke/smoke-test.ps1 -Verbose
```

## حالات الخروج

- **0**: جميع الاختبارات نجحت ✅
- **1**: فشل في اختبار أو أكثر ❌
