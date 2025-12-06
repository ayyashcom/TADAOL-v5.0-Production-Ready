# 🎯 Quick Reference Card - TADAOL Platform

> **طباعة هذا الملف أو احفظه في مفضلتك!**

---

## ⚡ البدء الفوري (2 دقيقة)

### Windows
```bash
./start-development.bat
```

### Mac / Linux
```bash
chmod +x start-development.sh
./start-development.sh
```

### ثم افتح
```
http://localhost:3000        👈 Frontend
http://localhost:7001/swagger 👈 API Testing
```

---

## 📚 اختر دورك

### Frontend Developer
```
1. اقرأ: docs/FRONTEND-INTEGRATION-COMPLETE.md
2. اقرأ: DEVELOPMENT-COMPLETE-SETUP.md
3. اقرأ: docs/DATA-MODELS-REFERENCE.md
4. ابدأ التطوير!
```

### Backend Developer
```
1. اقرأ: docs/BACKEND-DOCUMENTATION-COMPLETE.md
2. اقرأ: DEVELOPMENT-COMPLETE-SETUP.md
3. اقرأ: docs/DATA-MODELS-REFERENCE.md
4. ابدأ التطوير!
```

### QA / Tester
```
1. اقرأ: docs/SWAGGER-USAGE-GUIDE.md
2. اقرأ: docs/ERROR-HANDLING-GUIDE.md
3. افتح: http://localhost:7001/swagger
4. ابدأ الاختبار!
```

### DevOps
```
1. اقرأ: DEVELOPMENT-COMPLETE-SETUP.md
2. اقرأ: docs/deployment.md
3. راجع: docker-compose.yml
4. ابدأ التكوين!
```

---

## 🔗 الروابط الأساسية

| الخدمة | الرابط |
|--------|--------|
| 🎨 Frontend | http://localhost:3000 |
| 🔌 Backend | http://localhost:7001 |
| 📊 API Docs | http://localhost:7001/swagger |
| 💻 Health Check | http://localhost:7001/health |
| 🗄️ PgAdmin | http://localhost:5050 |
| 📖 Docs | docs/ folder |

---

## 💻 الأوامر الشائعة

### تشغيل الخدمات

```bash
# جميع الخدمات معاً
./start-development.bat          # Windows
./start-development.sh           # Mac/Linux

# أو يدوياً
docker-compose -f docker-compose.dev.yml up -d

# Frontend فقط
cd TadaolFrontend && npm start

# Backend فقط
cd src/Tadaol.API && dotnet run
```

### الاختبار

```bash
# Frontend tests
cd TadaolFrontend && npm test

# Backend tests
dotnet test

# مع Coverage
npm test -- --coverage
dotnet test /p:CollectCoverage=true
```

### إيقاف الخدمات

```bash
# Docker
docker-compose -f docker-compose.dev.yml down

# أو اضغط
Ctrl+C
```

### نظافة البيانات

```bash
# إعادة تعيين قاعدة البيانات
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up -d
```

---

## 📁 الملفات المهمة

### للبدء
```
✅ START-HERE-INTEGRATED.md
✅ QUICK-START.md
✅ DEVELOPMENT-COMPLETE-SETUP.md
```

### للتطوير
```
✅ DEVELOPMENT-WORKFLOW-GUIDE.md
✅ docs/FRONTEND-INTEGRATION-COMPLETE.md
✅ docs/BACKEND-DOCUMENTATION-COMPLETE.md
```

### للمراجعة
```
✅ docs/DATA-MODELS-REFERENCE.md
✅ docs/ERROR-HANDLING-GUIDE.md
✅ docs/SWAGGER-USAGE-GUIDE.md
```

### للنشر
```
✅ docs/deployment.md
✅ docker-compose.yml
✅ docker-compose.dev.yml
```

---

## 🆘 المشاكل الشائعة والحلول

### "Port 3000 already in use"
```bash
# Windows
netstat -ano | findstr :3000
taskkill /PID <PID> /F

# Mac/Linux
lsof -i :3000
kill -9 <PID>
```

### "Cannot connect to database"
```bash
# تحقق من Docker
docker-compose -f docker-compose.dev.yml ps

# إعادة تشغيل
docker-compose -f docker-compose.dev.yml down -v
docker-compose -f docker-compose.dev.yml up -d
```

### "API not responding"
```bash
# تحقق من الحالة
curl http://localhost:7001/health

# تحقق من السجلات
# في Terminal الخاص بـ Backend
```

### "npm install fails"
```bash
cd TadaolFrontend
rm -rf node_modules package-lock.json
npm install
```

---

## 🔄 سير العمل اليومي

### الصباح
```bash
1. git pull origin develop
2. ./start-development.bat (أو .sh)
3. npm start (في Frontend folder)
4. dotnet run (في Backend folder)
5. افتح http://localhost:3000
```

### خلال اليوم
```bash
1. قم بالتعديلات
2. اختبر (npm test / dotnet test)
3. Commit بنهاية كل مهمة
```

### نهاية اليوم
```bash
1. git status
2. git add .
3. git commit -m "your message"
4. git push origin feature-branch
5. Ctrl+C لإيقاف الخدمات
```

---

## 🎯 Git Workflow

### إنشاء ميزة جديدة
```bash
# تحديث قاعدة البيانات
git checkout develop
git pull origin develop

# إنشاء فرع جديد
git checkout -b feature/my-feature

# التطوير والـ commit
git add .
git commit -m "feat: description"

# الـ push
git push origin feature/my-feature

# إنشاء Pull Request على GitHub
```

### أنواع الـ Commits
```bash
feat: ✨ ميزة جديدة
fix: 🐛 إصلاح خطأ
docs: 📚 توثيق
style: 🎨 تنسيق
refactor: ♻️ إعادة هيكلة
perf: ⚡ أداء
test: 🧪 اختبارات
```

---

## 📊 هيكل المشروع

```
TadaolFrontend/        👈 React App
├── src/
│   ├── components/   (React Components)
│   ├── pages/       (Pages)
│   ├── services/    (API Calls)
│   ├── store/       (Redux)
│   └── types/       (TypeScript)
└── .env.example

src/Tadaol.API/        👈 .NET API
├── Controllers/      (API Endpoints)
├── Services/         (Business Logic)
├── Models/           (DTOs)
└── Dockerfile.dev

docs/                 👈 Documentation
├── FRONTEND-INTEGRATION-COMPLETE.md
├── BACKEND-DOCUMENTATION-COMPLETE.md
└── ... (more docs)
```

---

## 🔐 Environment Variables

### Frontend (.env)
```env
REACT_APP_API_URL=http://localhost:7001
REACT_APP_WS_URL=ws://localhost:7001/tradingHub
REACT_APP_API_TIMEOUT=30000
REACT_APP_ENV=development
```

### Backend (appsettings.Development.json)
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Database=tadaol_db;Username=postgres;Password=12345"
  },
  "Jwt": {
    "SecretKey": "your-secret-key",
    "ExpirationMinutes": 60
  }
}
```

---

## 📞 الدعم

| المورد | الرابط |
|--------|--------|
| GitHub | https://github.com/ayyashcom/tadaol-platform |
| Issues | https://github.com/ayyashcom/tadaol-platform/issues |
| Discussions | https://github.com/ayyashcom/tadaol-platform/discussions |
| Email | dev-team@tadaol.com |

---

## ✅ Checklist البدء

- [ ] قرأت هذا الملف (2 دقيقة)
- [ ] شغّلت ./start-development.bat
- [ ] افتحت http://localhost:3000
- [ ] افتحت http://localhost:7001/swagger
- [ ] اخترت ملف التوثيق الخاص بي
- [ ] طرحت سؤالي الأول! 🎉

---

## 🎓 المراجع السريعة

### Frontend Stack
```
React 18
TypeScript
Material-UI
Redux
Axios
```

### Backend Stack
```
.NET 7
C#
Entity Framework
PostgreSQL
JWT Auth
```

### DevOps
```
Docker
Docker Compose
PostgreSQL 15
Redis 7
```

---

## 🚀 الخطوات التالية

1. اقرأ START-HERE-INTEGRATED.md
2. شغّل ./start-development.bat
3. افتح http://localhost:3000
4. اختر دورك واقرأ التوثيق
5. ابدأ التطوير!

---

**📌 احفظ هذا الملف في المفضلة - ستحتاجه دائماً!**

**🎉 مرحباً بك في TADAOL Platform!**

---

*آخر تحديث: نوفمبر 2025*
