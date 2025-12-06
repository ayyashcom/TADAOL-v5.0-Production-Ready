# ⚡ 3 خطوات لتشغيل المشروع الآن

## ✅ الخطوة 1: التحضير (30 ثانية)

```powershell
# انسخ الملفات الضرورية
Copy-Item Dockerfile.new Dockerfile
Copy-Item .env.docker .env

# اختياري: عدّل كلمات المرور في .env
notepad .env
```

---

## ✅ الخطوة 2: الاختيار (اختر واحداً فقط)

### 🟢 الخيار الأول: script PowerShell (الموصى به)

```powershell
# تشغيل بسيط
.\build-and-deploy.ps1 up

# ✅ هذا كل شيء! سيأخذ 5-10 دقائق للبناء الأول
```

### 🔵 الخيار الثاني: Docker Compose

```bash
docker-compose -f docker-compose.production.yml up -d --build

# ✅ هذا كل شيء!
```

### 🟣 الخيار الثالث: مع أدوات التطوير

```bash
# إذا أردت Adminer و Redis Commander:
docker-compose -f docker-compose.production.yml --profile dev up -d --build

# أو استخدم script:
.\build-and-deploy.ps1 dev
```

---

## ✅ الخطوة 3: التحقق (30 ثانية)

```powershell
# فحص الخدمات
docker-compose -f docker-compose.production.yml ps

# اختبر API
curl http://localhost:7001/health

# فتح التطبيق
Start-Process http://localhost:3000
```

---

## 🎉 انتهى!

### ✨ الخدمات المتاحة:

| الخدمة | العنوان | الحالة |
|-------|--------|---------|
| **API** | http://localhost:7001 | ✅ جاهزة |
| **Frontend** | http://localhost:3000 | ✅ جاهزة |
| **Database** (Adminer) | http://localhost:8080 | ✅ جاهزة (إذا استخدمت dev) |
| **Redis** (Commander) | http://localhost:8081 | ✅ جاهزة (إذا استخدمت dev) |

---

## 🚨 إذا حدثت مشكلة

```powershell
# حذف وإعادة من جديد
docker-compose -f docker-compose.production.yml down -v
docker-compose -f docker-compose.production.yml up -d --build
```

---

## 📚 المزيد من الأوامر المفيدة

```powershell
# عرض السجلات (Ctrl+C للخروج)
docker-compose -f docker-compose.production.yml logs -f api

# إيقاف الخدمات
docker-compose -f docker-compose.production.yml down

# إعادة تشغيل
docker-compose -f docker-compose.production.yml restart

# تنظيف كامل
.\build-and-deploy.ps1 clean
```

---

## ⏱️ المدة المتوقعة

- **البناء الأول:** 5-10 دقائق ⏳
- **البنالات التالية:** 1-2 دقيقة ⚡
- **التشغيل:** فوري بعد البناء ✅

---

## 🎯 كل ما تحتاجه

✅ `Dockerfile.new` - تم إنشاؤه  
✅ `docker-compose.production.yml` - تم إنشاؤه  
✅ `.env.docker` - تم إنشاؤه  
✅ `build-and-deploy.ps1` - تم إنشاؤه  

**البداية الآن:**
```powershell
Copy-Item Dockerfile.new Dockerfile
Copy-Item .env.docker .env
.\build-and-deploy.ps1 up
```

**🚀 سيكون مشروعك جاهزاً في دقائق!**
