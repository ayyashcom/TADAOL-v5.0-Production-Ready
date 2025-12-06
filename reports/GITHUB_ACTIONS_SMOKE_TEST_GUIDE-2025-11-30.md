# دليل الفحص الشامل لـ GitHub Actions و Smoke Test
**التاريخ:** 30 نوفمبر 2025  
**الوقت:** 18:31 UTC  
**الريبو:** TADAOL-v5-real

---

## 🔍 حالة GitHub Actions الحالية

### الـ Workflows المتاحة:
1. **🏗️ Build and Test** (ID: 211594185) - نشط
2. **CI/CD Pipeline** (ID: 211594186) - نشط
3. **Deploy K8s** (ID: 211594187) - نشط
4. **Docker Build & Push** (ID: 211594188) - نشط
5. **Docker Build & Deploy** (ID: 211594189) - نشط
6. **🔥 SMOKE TEST – Critical Flow Protection** (ID: 211594190) - نشط

---

## 🚀 Smoke Test Workflow التفاصيل الكاملة

### التشغيل التلقائي:
- **عند Push:** `push` إلى `main` branch
- **عند Pull Request:** `pull_request` إلى `main` branch
- **لا يدعم التشغيل اليدوي:** لا يوجد `workflow_dispatch` trigger

### خطوات التنفيذ:
1. **Checkout code** - سحب الكود
2. **Setup .NET 8.0.x** - إعداد بيئة .NET
3. **Restore dependencies** - استعادة الاعتماديات
4. **Build project** - بناء المشروع في وضع Release
5. **Start API in background** - تشغيل API في الخلفية
6. **Wait for server** - انتظار 15 ثانية لتشغيل الخادم
7. **Run Smoke Test Suite** - تشغيل اختبارات الدخان
8. **Upload logs on failure** - رفع السجلات عند الفشل

---

## 📋 طرق تشغيل Smoke Test

### الطريقة 1: التشغيل التلقائي (موصى به)
```bash
# أي push إلى main سيشغل Smoke Test تلقائياً
git push origin-new main
```

### الطريقة 2: إنشاء Pull Request
```bash
# إنشاء pull request سيشغل Smoke Test تلقائياً
gh pr create --base main --head feature-branch --title "Test Smoke"
```

### الطريقة 3: تعديل الـ workflow لدعم التشغيل اليدوي

#### أ. فتح ملف الـ workflow:
```bash
code .github/workflows/smoke-test.yml
```

#### ب. إضافة `workflow_dispatch` trigger:
```yaml
name: "SMOKE TEST – Critical Flow Protection"

on:
  workflow_dispatch:  # إضافة هذا السطر
  push:
    branches: [ main ]
  pull_request:
    branches: [ main ]

jobs:
  smoke-test:
    # ... باقي الـ content
```

#### ج. تشغيل يدوياً بعد التعديل:
```bash
gh workflow run "SMOKE TEST – Critical Flow Protection" --repo ayyashcom/TADAOL-v5-real
```

---

## 🔧 أوامر الفحص والمراقبة

### فحص حالة الـ workflows:
```bash
# عرض جميع الـ workflows
gh workflow list --repo ayyashcom/TADAOL-v5-real

# عرض حالة تشغيل معين
gh workflow view 211594190 --repo ayyashcom/TADAOL-v5-real

# عرض سجل التشغيلات
gh run list --workflow=211594190 --repo ayyashcom/TADAOL-v5-real
```

### مراقبة التشغيل الحالي:
```bash
# عرض آخر تشغيل
gh run view --repo ayyashcom/TADAOL-v5-real

# عرض تشغيل معين
gh run view RUN_ID --repo ayyashcom/TADAOL-v5-real

# مراقبة مباشرة
gh run watch RUN_ID --repo ayyashcom/TADAOL-v5-real
```

### عرض الـ logs:
```bash
# عرض logs للتشغيل
gh run view RUN_ID --repo ayyashcom/TADAOL-v5-real --log

# عرض logs لوظيفة معينة
gh run view RUN_ID --repo ayyashcom/TADAOL-v5-real --job=JOB_ID --log
```

---

## 📊 تفسير نتائج Smoke Test

### حالات النجاح:
- ✅ **Server starts** - الخادم يبدأ خلال 15 ثانية
- ✅ **Swagger accessible** - http://localhost:7002/swagger يعود بـ 200
- ✅ **All tests pass** - جميع 11 اختبار تنجح
- ✅ **No errors in logs** - لا توجد أخطاء في السجلات

### حالات الفشل الشائعة:
- ❌ **Server timeout** - الخادم لا يبدأ خلال 15 ثانية
- ❌ **Build failures** - أخطاء في البناء
- ❌ **Network issues** - مشاكل في الاتصال بالـ endpoints
- ❌ **Authentication errors** - مشاكل في المصادقة

---

## 🚨 استكشاف الأخطاء وإصلاحها

### 1. فشل بدء الخادم:
```bash
# تحقق من الـ port
netstat -an | findstr :7002

# تشغيل يدوي للاختبار
cd src/Tadaol.API
dotnet run --urls=http://localhost:7002
```

### 2. فشل الاختبارات:
```bash
# تشغيل Smoke Test محلياً
cd tests/smoke
powershell -ExecutionPolicy Bypass -File .\smoke-test.ps1

# تشغيل مع تفاصيل
powershell -ExecutionPolicy Bypass -File .\smoke-test.ps1 -Verbose
```

### 3. فشل الـ build:
```bash
# بناء محلي للتشخيص
dotnet build --configuration Release --verbosity normal

# فحص الاعتماديات
dotnet restore --verbosity normal
```

---

## 📈 تحسين الـ Performance

### تقليل وقت التشغيل:
1. **Parallel execution** - تشغيل الاختبارات بالتوازي
2. **Faster server startup** - تحسين إعدادات بدء التشغيل
3. **Optimized Docker layers** - تحسين طبقات Docker

### زيادة الموثوقية:
1. **Retry mechanisms** - إعادة محاولة الفشل
2. **Health checks** - فحوص صحية دورية
3. **Graceful shutdown** - إيقاف أنيق للخدمات

---

## 🎯 أفضل الممارسات

### 1. التشغيل المنتظم:
- تشغيل Smoke Test بعد كل تغيير كبير
- فحص النتائج بشكل دوري
- مراقبة الأداء عبر الزمن

### 2. إدارة النتائج:
- حفظ تقارير النتائج
- تحليل الاتجاهات والمشاكل المتكررة
- تحسين العتبات والمعايير

### 3. التكامل المستمر:
- ربط نتائج Smoke Test بـ notifications
- إعداد alerts للفشل المتكرر
- تكامل مع أدوات المراقبة

---

## 📞 المساعدة والدعم

### أوامر سريعة للفحص:
```bash
# فحص سريع للحالة
gh api repos/ayyashcom/TADAOL-v5-real/actions/workflows

# عرض التشغيلات الأخيرة
gh run list --repo ayyashcom/TADAOL-v5-real --limit=10

# فتح الريبو في المتصفح
gh repo view ayyashcom/TADAOL-v5-real --web
```

### روابط مفيدة:
- **GitHub Actions:** https://github.com/ayyashcom/TADAOL-v5-real/actions
- **Smoke Test Workflow:** https://github.com/ayyashcom/TADAOL-v5-real/actions/workflows/smoke-test.yml
- **Main Branch:** https://github.com/ayyashcom/TADAOL-v5-real/tree/main

---

**الخلاصة:** Smoke Test جاهز للتشغيل التلقائي مع كل push إلى main branch. يمكنك تشغيله يدوياً عبر push بسيط أو سحب request.

*آخر تحديث: 30 نوفمبر 2025 - 18:31 UTC*
