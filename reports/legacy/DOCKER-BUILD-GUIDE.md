# دليل تشغيل TADAOL Platform على Docker

## المتطلبات
- Docker Desktop مثبت ومشغل
- PowerShell (Windows)
- .NET 9 SDK (اختياري - للتطوير المحلي)

## الملفات المهمة

- `Dockerfile.new` - تم تحسينه: يحتوي على جميع المشاريع، retry logic، وبيئة آمنة
- `docker-compose.production.yml` - ملف docker-compose الجديد الكامل مع Frontend و API و قواعد البيانات
- `.env.docker` - ملف البيئة الموصى به للإنتاج

## الخطوات

### 1. التحضير

```powershell
# انسخ الملف الأصلي للنسخ الاحتياطية
Copy-Item Dockerfile Dockerfile.backup

# انسخ ملف البيئة
Copy-Item .env.docker .env

# تحديث كلمات المرور والمفاتيح الحساسة في .env
notepad .env
```

### 2. البناء والتشغيل (الطريقة السريعة)

```powershell
# تشغيل جميع الخدمات (db, redis, api, frontend)
docker-compose -f docker-compose.production.yml up -d --build

# للتطوير (مع adminer و redis-commander):
docker-compose -f docker-compose.production.yml --profile dev up -d --build

# عرض السجلات
docker-compose -f docker-compose.production.yml logs -f api

# إيقاف الخدمات
docker-compose -f docker-compose.production.yml down
```

### 3. التحقق من الحالة

```powershell
# فحص الخدمات
docker-compose -f docker-compose.production.yml ps

# فحص سجلات API
docker-compose -f docker-compose.production.yml logs api

# فحص صحة الخدمات
docker-compose -f docker-compose.production.yml ps --health

# الوصول للـ API
curl http://localhost:7001/health

# الوصول للـ Frontend
Start-Process http://localhost:3000

# أدوات التطوير (إذا استخدمت --profile dev):
# - Adminer (إدارة قاعدة البيانات): http://localhost:8080
# - Redis Commander: http://localhost:8081
```

## حل المشاكل الشائعة

### مشكلة: فشل البناء "dotnet build failed"

**الحل:**
```powershell
# حذف الصور القديمة والخاويات
docker system prune -a

# بناء من جديد بدون cache
docker-compose -f docker-compose.production.yml build --no-cache api

# ثم التشغيل
docker-compose -f docker-compose.production.yml up api
```

### مشكلة: Port تم استخدامه بالفعل

```powershell
# عرض العمليات على المنافذ
Get-NetTCPConnection -State Listen | Select-Object LocalPort, OwningProcess

# إيقاف جميع حاويات Docker
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)
```

### مشكلة: الـ API لا يتصل بـ Database

```powershell
# تحقق من أن database سليمة:
docker-compose -f docker-compose.production.yml logs db

# أعد تشغيل الجميع:
docker-compose -f docker-compose.production.yml restart

# أو من جديد تماماً:
docker-compose -f docker-compose.production.yml down -v
docker-compose -f docker-compose.production.yml up -d --build
```

## التحسينات المضافة

✅ **Dockerfile المحسّن:**
- إضافة جميع المشاريع المفقودة (SharedKernel, AiContext, TradingContext, UserContext)
- إضافة retry logic لـ dotnet restore
- أمان أفضل: استخدام non-root user
- استخدام release mode بدل debug
- تسريع البناء بسبب الـ caching الأفضل

✅ **docker-compose المحسّن:**
- إضافة Frontend مع Nginx
- صحة أفضل للخدمات
- إدارة موارد أفضل (memory limits)
- شبكة منفصلة وأمنة
- دعم profiles للتطوير والإنتاج

✅ **متغيرات البيئة:**
- جميع الإعدادات في ملف .env واحد
- قيم افتراضية آمنة
- توضيح كامل لكل متغير

## أوقات البناء المتوقعة

- **البناء الأول:** 3-5 دقائق (يتم تحميل الـ NuGet packages)
- **البنالات التالية:** 1-2 دقيقة (caching يساعد)
- **بدون cache:** 5-10 دقائق

## التشغيل الفوري

للتشغيل الفوري بدون انتظار:

```powershell
# انسخ الـ Dockerfile الجديد
Copy-Item Dockerfile.new Dockerfile

# شغّل مباشرة
docker-compose -f docker-compose.production.yml up -d --build

# شاهد التقدم
docker-compose -f docker-compose.production.yml logs -f api
```

## الملاحظات المهمة

⚠️ **الأمان:**
- غيّر جميع كلمات المرور في .env قبل الإنتاج
- لا تُشارك .env مع الآخرين
- استخدم secrets في Kubernetes للإنتاج

⚠️ **الموارد:**
- تأكد من أن Docker يملك 2GB RAM على الأقل
- API يأخذ حوالي 512MB من الذاكرة

⚠️ **النسخ الاحتياطية:**
- البيانات محفوظة في volumes
- لحفظ بيانات Database:
  ```powershell
  docker-compose -f docker-compose.production.yml exec db pg_dump -U tadaol_user tadaol_db > backup.sql
  ```
