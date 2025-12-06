# 🚀 TADAOL Platform - Docker Quick Start

## ⚡ التشغيل الفوري (Windows)

```powershell
# تشغيل جميع الخدمات (Database + Cache + API + Frontend)
.\build-and-deploy.ps1 up

# أو مع أدوات التطوير (Adminer + Redis Commander):
.\build-and-deploy.ps1 dev
```

## ⚡ التشغيل الفوري (Linux/Mac)

```bash
# جعل الـ script قابلاً للتنفيذ
chmod +x build-and-deploy.sh

# التشغيل
./build-and-deploy.sh up

# مع أدوات التطوير:
./build-and-deploy.sh dev
```

---

## 📖 الروابط المهمة

بعد التشغيل، ستجد:

- **API Health Check:** http://localhost:7001/health
- **Frontend App:** http://localhost:3000
- **Database Management (Adminer):** http://localhost:8080
- **Redis Manager:** http://localhost:8081

---

## 📝 الملفات الجديدة

| الملف | الوصف |
|------|-------|
| `Dockerfile.new` | API محسّن مع جميع المشاريع |
| `docker-compose.production.yml` | كامل: DB + Cache + API + Frontend |
| `.env.docker` | متغيرات البيئة الموصى بها |
| `build-and-deploy.ps1` | أتمتة PowerShell (Windows) |
| `build-and-deploy.sh` | أتمتة Bash (Linux/Mac) |
| `DOCKER-BUILD-GUIDE.md` | دليل شامل |
| `DOCKER-SOLUTION-SUMMARY.md` | ملخص الحل |

---

## ⚠️ قبل الإنتاج

1. **عدّل `.env` بكلمات مرور قوية:**
   ```
   DB_PASSWORD=YOUR_STRONG_PASSWORD
   REDIS_PASSWORD=YOUR_STRONG_PASSWORD
   JWT_SECRET_KEY=RANDOM_32_CHARS_MINIMUM
   ```

2. **لا تُشارك `.env`** - احفظه في `.gitignore`

3. **فعّل HTTPS في production**

---

## 🛠️ الأوامر الأساسية

### PowerShell (Windows)

```powershell
.\build-and-deploy.ps1 up          # بناء وتشغيل
.\build-and-deploy.ps1 logs        # عرض السجلات
.\build-and-deploy.ps1 restart     # إعادة تشغيل
.\build-and-deploy.ps1 down        # إيقاف
.\build-and-deploy.ps1 clean       # تنظيف كامل
```

### Bash (Linux/Mac)

```bash
./build-and-deploy.sh up          # بناء وتشغيل
./build-and-deploy.sh logs        # عرض السجلات
./build-and-deploy.sh restart     # إعادة تشغيل
./build-and-deploy.sh down        # إيقاف
./build-and-deploy.sh clean       # تنظيف كامل
```

### Docker Compose مباشرة

```bash
# التشغيل
docker-compose -f docker-compose.production.yml up -d --build

# مع أدوات التطوير
docker-compose -f docker-compose.production.yml --profile dev up -d --build

# عرض الحالة
docker-compose -f docker-compose.production.yml ps

# السجلات
docker-compose -f docker-compose.production.yml logs -f api

# الإيقاف
docker-compose -f docker-compose.production.yml down
```

---

## 🔧 حل مشاكل شائعة

### ❌ "Port already in use"
```bash
docker stop $(docker ps -aq)
docker rm $(docker ps -aq)
```

### ❌ "Build failed"
```bash
# بناء بدون cache
docker-compose -f docker-compose.production.yml build --no-cache
```

### ❌ "API cannot connect to database"
```bash
# أعد تشغيل الجميع
docker-compose -f docker-compose.production.yml down -v
docker-compose -f docker-compose.production.yml up -d --build
```

---

## 📊 أوقات البناء

- **البناء الأول:** 5-10 دقائق
- **البنالات التالية:** 1-2 دقيقة
- **بدون cache:** 5-10 دقائق

---

## 📚 المزيد من المعلومات

- **دليل شامل:** اقرأ `DOCKER-BUILD-GUIDE.md`
- **ملخص الحل:** اقرأ `DOCKER-SOLUTION-SUMMARY.md`

---

## ✅ جاهز للتشغيل!

```bash
# Windows
.\build-and-deploy.ps1 up

# Linux/Mac
./build-and-deploy.sh up
```

🎉 **المشروع سيكون جاهزاً في دقائق قليلة!**
