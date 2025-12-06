# 🔗 دليل الروابط والأدوات الكامل

## 📍 الروابط الأساسية

### التطبيق والخدمات الرئيسية

| الخدمة | الرابط | المنفذ | الوصف |
|--------|--------|--------|-------|
| 🎨 **Frontend** | http://localhost:3000 | 3000 | الواجهة الأمامية |
| 🔌 **Backend API** | http://localhost:7001 | 7001 | الخادم الخلفي |
| 💻 **Health Check** | http://localhost:7001/health | 7001 | فحص صحة النظام |

### أدوات الإدارة والاختبار

| الأداة | الرابط | المنفذ | الوصف |
|-------|--------|--------|-------|
| 📋 **Swagger UI** | http://localhost:7001/swagger | 7001 | توثيق واختبار API |
| 🗄️ **Adminer** | http://localhost:8080 | 8080 | إدارة قاعدة البيانات |
| 📦 **Redis Commander** | http://localhost:8081 | 8081 | إدارة الذاكرة المؤقتة |

### أدوات المراقبة المتقدمة

| الأداة | الرابط | المنفذ | الوصف |
|-------|--------|--------|-------|
| 🔍 **Jaeger** | http://localhost:16686 | 16686 | تتبع موزع (Tracing) |
| 📊 **OpenTelemetry** | http://localhost:8888 | 8888 | جمع البيانات والـ Metrics |

### قواعد البيانات والذاكرة

| الخدمة | الرابط | المنفذ | الوصف |
|--------|--------|--------|-------|
| 🗄️ **PostgreSQL** | localhost:5432 | 5432 | قاعدة البيانات الرئيسية |
| 📦 **Redis** | localhost:6379 | 6379 | الذاكرة المؤقتة |

---

## 🎯 الروابط حسب الحاجة

### 🧪 للاختبار السريع
```
👉 اذهب إلى: http://localhost:7001/swagger
✅ اختر endpoint أي واحد
✅ اضغط "Try it out"
✅ أدخل البيانات
✅ اضغط "Execute"
```

### 📊 لمراقبة البيانات
```
👉 اذهب إلى: http://localhost:8080 (Adminer)
✅ استخدم بيانات PostgreSQL
✅ تصفح الجداول
✅ نفذ استعلامات SQL
```

### 🎨 للتطوير الأمامي
```
👉 اذهب إلى: http://localhost:3000
✅ رؤية التطبيق مباشرة
✅ Hot reload تلقائي
✅ تصحيح الأخطاء مباشرة
```

### 📈 لتحليل الأداء
```
👉 اذهب إلى: http://localhost:16686 (Jaeger)
✅ ابحث عن الطلبات البطيئة
✅ حلل الـ Spans
✅ افهم الأداء
```

### 💾 لمراقبة Cache
```
👉 اذهب إلى: http://localhost:8081 (Redis Commander)
✅ شاهد مفاتيح Redis
✅ افحص القيم
✅ احذف البيانات
```

---

## 🔐 بيانات الدخول الافتراضية

### PostgreSQL (Adminer)
```
النظام:        PostgreSQL
الخادم:        postgres (أو localhost:5432)
المستخدم:     postgres
كلمة المرور:  12345
قاعدة البيانات: tadaol_db
```

### PgAdmin (إذا كان مثبتاً)
```
البريد الإلكتروني: admin@tadaol.com
كلمة المرور:      admin
```

---

## 📁 ملفات التكوين

### ملفات Docker Compose
```
docker-compose.yml              ← الإعداد الافتراضي
docker-compose.dev.yml          ← بيئة التطوير
docker-compose.full.yml         ← الإعداد الكامل
docker-compose.observability.yml ← المراقبة
docker-compose.debug.yml        ← التصحيح
docker-compose.frontend-only.yml ← الواجهة فقط
docker-compose.unleash.yml      ← Feature Flags
```

### ملفات البدء
```
start-development.bat           ← Windows
start-development.sh            ← Mac/Linux
```

### أدوات البناء
```
Makefile                        ← أوامر make
Taskfile.yml                    ← مهام Task
TadaolTradingPlatform.sln       ← Visual Studio
```

---

## 🚀 الأوامر الشاملة

### البدء
```bash
# الطريقة السريعة (موصى بها)
./start-development.bat

# أو يدوياً
docker-compose -f docker-compose.dev.yml up -d

# مع المراقبة
docker-compose -f docker-compose.observability.yml up -d
```

### التطوير
```bash
# Frontend
cd TadaolFrontend
npm install
npm start

# Backend
cd src/Tadaol.API
dotnet build
dotnet run

# Tests
npm test        # Frontend
dotnet test     # Backend
```

### الإيقاف والتنظيف
```bash
# إيقاف الخدمات
docker-compose down

# حذف كل البيانات
docker-compose down -v

# إعادة تشغيل خدمة
docker-compose restart tadaol-api
```

### المراقبة
```bash
# عرض السجلات
docker-compose logs -f

# سجلات خدمة معينة
docker-compose logs -f tadaol-api
docker-compose logs -f postgres

# حالة الخدمات
docker-compose ps
```

---

## 📚 الملفات الموصى بها للقراءة

### للبدء السريع
1. 📖 `QUICK_START.md` - ابدأ هنا
2. 📖 `QUICK-VISUAL-GUIDE-AR.md` - دليل بسيط
3. 📖 `BEST-DEVELOPMENT-PANELS-QUICK.md` - الملخص

### للتطوير
1. 📖 `DEVELOPMENT-WORKFLOW-GUIDE.md` - سير العمل
2. 📖 `DEVELOPMENT-PANELS-GUIDE-AR.md` - الدليل الشامل
3. 📖 `docs/SWAGGER-USAGE-GUIDE.md` - استخدام Swagger

### للمزيد
1. 📖 `docs/BACKEND-DOCUMENTATION-COMPLETE.md` - Backend
2. 📖 `docs/FRONTEND-INTEGRATION-COMPLETE.md` - Frontend
3. 📖 `docs/ERROR-HANDLING-GUIDE.md` - معالجة الأخطاء
4. 📖 `docs/DATA-MODELS-REFERENCE.md` - نماذج البيانات

---

## 🎯 الخطوات الأولى (5 دقائق)

### 1. البدء
```bash
./start-development.bat
```

### 2. الانتظار (2 دقيقة)
```
⏳ جاري التحميل...
✅ الكل جاهز!
```

### 3. فتح الروابط
```
Frontend:      http://localhost:3000
API Docs:      http://localhost:7001/swagger
Database:      http://localhost:8080
Cache:         http://localhost:8081
```

### 4. الاختبار
```
1. اذهب إلى Swagger
2. اختر endpoint
3. اضغط "Try it out"
4. انسخ البيانات
5. اضغط "Execute"
```

### 5. البدء
```
ابدأ التطوير! 🚀
```

---

## 💡 نصائح مفيدة

### إذا لم تعمل الخدمات
```bash
# 1. تحقق من Docker
docker --version

# 2. تحقق من المنافذ المشغولة
netstat -an | grep LISTEN

# 3. أعد التشغيل
docker-compose down
docker-compose up -d
```

### إذا لم تتصل بقاعدة البيانات
```bash
# 1. تحقق من أن PostgreSQL يعمل
docker ps

# 2. اختبر الاتصال
psql -h localhost -U postgres -d tadaol_db

# 3. تحقق من بيانات الدخول
echo $DATABASE_CONNECTION
```

### إذا كان المنفذ مشغول (Windows)
```powershell
# البحث عن العملية
netstat -ano | findstr :7001

# حذف العملية
taskkill /PID <PID> /F
```

---

## 🎓 الموارد الإضافية

### التوثيق الرسمي
- 🔗 GitHub: https://github.com/ayyashcom/tadaol-platform
- 📖 Docs: `/docs` folder

### المساعدة
- ❓ Questions: Check the issues
- 🐛 Bugs: Report on GitHub
- 💬 Discussion: GitHub Discussions

---

## ✅ قائمة التحقق

- [ ] Docker مثبت
- [ ] Docker Compose مثبت
- [ ] المشروع مستنسخ
- [ ] تشغيل البرنامج النصي نجح
- [ ] الروابط تعمل
- [ ] Swagger يفتح
- [ ] Adminer يفتح
- [ ] Frontend يفتح

---

## 🎉 النتيجة النهائية

```
✅ جميع الروابط متاحة
✅ جميع الأدوات جاهزة
✅ البيئة مهيأة للتطوير
✅ يمكنك البدء الآن!
```

---

## 📞 الدعم السريع

| المشكلة | الحل |
|--------|------|
| تطبيق لا يفتح | تحقق من Docker، أعد التشغيل |
| قاعدة بيانات لا تتصل | تحقق من بيانات الدخول، أعد PostgreSQL |
| API خطأ | افحص السجلات، تحقق من المشروع |
| الأداء بطيء | استخدم Jaeger، حلل الـ Traces |

---

**آخر تحديث**: 22 نوفمبر 2025  
**الحالة**: ✅ جميع الروابط متحققة وجاهزة
