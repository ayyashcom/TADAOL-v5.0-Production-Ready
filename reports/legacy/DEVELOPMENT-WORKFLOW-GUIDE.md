# 🔄 سير العمل المتكامل - Complete Development Workflow

> دليل شامل لسير العمل اليومي والحياة الكاملة للمشروع من التطوير إلى الإنتاج

---

## 📋 جدول المحتويات

1. [الإعداد الأولي](#الإعداد-الأولي)
2. [سير العمل اليومي](#سير-العمل-اليومي)
3. [تطوير ميزة جديدة](#تطوير-ميزة-جديدة)
4. [الاختبار](#الاختبار)
5. [مراجعة الكود](#مراجعة-الكود)
6. [النشر](#النشر)
7. [المراقبة](#المراقبة)

---

## 🚀 الإعداد الأولي

### أول تشغيل (One-time Setup)

#### 1. استنساخ المستودع

```bash
git clone https://github.com/ayyashcom/tadaol-platform.git
cd tadaol-platform
```

#### 2. إنشاء فروع محلية

```bash
git checkout -b develop origin/develop
git checkout -b master origin/master
git checkout develop
```

#### 3. تثبيت المتطلبات

```bash
# Install Node.js dependencies
cd TadaolFrontend
npm install

# Install .NET dependencies
cd ../src/Tadaol.API
dotnet restore
```

#### 4. إعداد البيئة

```bash
# Frontend
cd TadaolFrontend
cp .env.example .env
# حرر .env وأضف القيم الصحيحة

# Backend
cd ../src/Tadaol.API
# تأكد من appsettings.Development.json
```

#### 5. إعداد قاعدة البيانات

```bash
# خيار 1: Docker (الموصى به)
docker-compose -f docker-compose.dev.yml up -d

# خيار 2: PostgreSQL محلي
psql -U postgres -c "CREATE DATABASE tadaol_db;"

# تشغيل Migrations
cd src/Tadaol.API
dotnet ef database update
```

#### 6. اختبر الإعداد

```bash
# تحقق من Backend
curl http://localhost:7001/health

# تحقق من Frontend
npm start
# open http://localhost:3000
```

---

## 📅 سير العمل اليومي

### صباح الشغل

```bash
# 1. قم بـ Update من المستودع
git fetch origin
git pull origin develop

# 2. إذا كان هناك تغييرات في package.json
npm install
dotnet restore

# 3. ابدأ البيئة
docker-compose -f docker-compose.dev.yml up -d

# أو إذا كنت تشغل محلياً:
# Terminal 1
cd src/Tadaol.API
dotnet run

# Terminal 2
cd TadaolFrontend
npm start

# 4. افتح المتصفح
open http://localhost:3000
```

### خلال اليوم - تطوير Commit واحد

```bash
# 1. إنشاء فرع للميزة
git checkout -b feature/short-description

# 2. قم بالتعديلات
# - عدّل الملفات المطلوبة
# - اختبر التغييرات محلياً
# - تأكد من عدم وجود أخطاء

# 3. Commit التغييرات
git add .
git commit -m "feat: description of changes"

# ملاحظة: استخدم هذه البادئات:
# feat: للميزات الجديدة
# fix: لإصلاح الأخطاء
# docs: للتوثيق
# style: لتنسيق الكود
# refactor: لإعادة تنظيم
# perf: لتحسينات الأداء
# test: للاختبارات
```

### إنهاء اليوم

```bash
# 1. اختبر كل شيء
npm test                    # Frontend
dotnet test                # Backend

# 2. Push التغييرات
git push origin feature/short-description

# 3. أنشئ Pull Request
# على GitHub

# 4. إيقاف البيئة
docker-compose -f docker-compose.dev.yml stop

# أو إذا كنت تشغل محلياً:
# Ctrl+C في كل Terminal
```

---

## 🎯 تطوير ميزة جديدة

### السيناريو: إضافة صفحة جديدة لعرض التحليلات

#### الخطوة 1: التخطيط

```
Requirement: إضافة صفحة Analytics
- عرض الرسوم البيانية
- مرشحات زمنية
- تحميل البيانات من API

Tasks:
1. Backend: إنشاء API endpoint /api/analytics
2. Frontend: إنشاء صفحة Analytics
3. Frontend: إضافة Routing
4. Test: اختبار التكامل
5. Docs: توثيق الـ API
```

#### الخطوة 2: إنشاء فرع

```bash
git checkout develop
git pull origin develop
git checkout -b feature/analytics-page

# تسمية واضحة:
# feature/auth-two-factor
# feature/trading-orders-history
# feature/portfolio-rebalancing
# fix/order-validation-bug
# docs/api-documentation
```

#### الخطوة 3: تطوير Backend

```typescript
// src/Tadaol.API/Controllers/AnalyticsController.cs
[ApiController]
[Route("api/[controller]")]
[Authorize]
public class AnalyticsController : ControllerBase
{
    [HttpGet("portfolio-performance")]
    public async Task<IActionResult> GetPortfolioPerformance(
        [FromQuery] DateTime startDate,
        [FromQuery] DateTime endDate)
    {
        // Implementation
        return Ok(result);
    }
}
```

```bash
# Test Backend
dotnet test src/Tadaol.API.Tests
curl -X GET http://localhost:7001/api/analytics/portfolio-performance \
  -H "Authorization: Bearer YOUR_TOKEN"
```

#### الخطوة 4: تطوير Frontend

```typescript
// TadaolFrontend/src/pages/AnalyticsPage.tsx
import React, { useEffect, useState } from 'react';
import { analyticsService } from '../services/analyticsService';

export const AnalyticsPage: React.FC = () => {
  const [data, setData] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    const fetchData = async () => {
      try {
        const result = await analyticsService.getPortfolioPerformance();
        setData(result.data);
      } catch (error) {
        console.error('Error:', error);
      } finally {
        setLoading(false);
      }
    };

    fetchData();
  }, []);

  if (loading) return <div>Loading...</div>;

  return (
    <div className="analytics-page">
      <h1>Analytics</h1>
      {/* Render charts and data */}
    </div>
  );
};
```

```typescript
// TadaolFrontend/src/services/analyticsService.ts
export const analyticsService = {
  getPortfolioPerformance: (startDate?: Date, endDate?: Date) =>
    api.get('/analytics/portfolio-performance', {
      params: { startDate, endDate }
    }),
};
```

#### الخطوة 5: إضافة Routing

```typescript
// TadaolFrontend/src/App.tsx
import { AnalyticsPage } from './pages/AnalyticsPage';

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/dashboard" element={<DashboardPage />} />
        <Route path="/analytics" element={<AnalyticsPage />} />
        <Route path="/trading" element={<TradingPage />} />
        {/* Other routes */}
      </Routes>
    </BrowserRouter>
  );
}
```

#### الخطوة 6: الاختبار

```bash
# 1. اختبار محلي
npm start
# افتح http://localhost:3000/analytics
# اختبر الوظائف يدويا

# 2. اختبارات الوحدة
npm test -- AnalyticsPage.test.tsx

# 3. اختبارات Integration
npm test -- --testPathPattern="integration"

# 4. اختبارات Backend
dotnet test src/Tadaol.API.Tests
```

#### الخطوة 7: Commit والـ Push

```bash
# Commit Backend
git add src/Tadaol.API/Controllers/AnalyticsController.cs
git commit -m "feat: add analytics API endpoint"

# Commit Frontend
git add TadaolFrontend/src/pages/AnalyticsPage.tsx
git add TadaolFrontend/src/services/analyticsService.ts
git add TadaolFrontend/src/App.tsx
git commit -m "feat: add analytics page with charts"

# Commit Tests
git add tests/
git commit -m "test: add analytics integration tests"

# Commit Docs
git add docs/
git commit -m "docs: update API documentation with analytics endpoint"

# Push
git push origin feature/analytics-page
```

#### الخطوة 8: Pull Request

```markdown
# Title: Add Analytics Page

## Description
يضيف صفحة Analytics الجديدة لعرض أداء البورتفوليو مع رسوم بيانية تفاعلية.

## Changes
- Backend: إضافة Analytics API endpoint
- Frontend: إنشاء صفحة Analytics مع رسوم بيانية
- Tests: اختبارات شاملة للـ integration

## Related Issues
Closes #123

## Screenshots
[Add screenshots here]

## Checklist
- [x] Tested locally
- [x] Unit tests added
- [x] Documentation updated
- [x] No breaking changes
```

---

## 🧪 الاختبار

### اختبارات الوحدة (Unit Tests)

```bash
# Frontend
cd TadaolFrontend
npm test -- --watch

# Backend
cd src/Tadaol.API
dotnet test --watch
```

### اختبارات التكامل (Integration Tests)

```bash
# تأكد من تشغيل كل الخدمات
docker-compose -f docker-compose.dev.yml ps

# شغل الاختبارات
npm run test:integration
dotnet test tests/Tadaol.Integration.Tests
```

### اختبارات الأداء (Performance Tests)

```bash
# Frontend
npm run build
npm run analyze

# Backend
dotnet build -c Release
dotnet run -c Release
```

### اختبارات يدوية (Manual Testing)

```bash
# 1. اختبر السيناريوهات الشائعة
- تسجيل الدخول
- إنشاء أمر
- عرض البيانات
- معالجة الأخطاء

# 2. اختبر على أجهزة مختلفة
- Desktop
- Tablet
- Mobile

# 3. اختبر على متصفحات مختلفة
- Chrome
- Firefox
- Safari
- Edge
```

---

## 👥 مراجعة الكود (Code Review)

### قبل طلب المراجعة

```bash
# 1. تأكد من الكود
git log --oneline origin/develop..HEAD
# يجب أن ترى commits واضحة

# 2. اختبر مرة أخيرة
npm test
dotnet test

# 3. تحقق من الـ linting
npm run lint
dotnet format --verify-no-changes

# 4. قراءة التغييرات
git diff origin/develop..HEAD
```

### معايير المراجعة

```
Code Quality:
- [ ] الكود متبع معايير المشروع
- [ ] لا توجد أخطاء linting
- [ ] توثيق واضح للـ Functions
- [ ] معالجة الأخطاء موجودة

Functionality:
- [ ] الميزة تعمل كما هو متوقع
- [ ] لا توجد side effects غير متوقعة
- [ ] متوافقة مع الـ API

Testing:
- [ ] اختبارات شاملة
- [ ] Coverage > 80%
- [ ] تم اختبار الحالات الحدية

Performance:
- [ ] أداء معقول
- [ ] لا توجد memory leaks
- [ ] استجابة سريعة

Documentation:
- [ ] التوثيق محدث
- [ ] أمثلة واضحة
- [ ] شرح للتغييرات الكبيرة
```

### بعد المراجعة

```bash
# إذا طلبت تغييرات:
# 1. قم بالتعديلات
# 2. قم بـ commit جديد
git add .
git commit -m "chore: address code review feedback"
git push origin feature/analytics-page

# 3. رد على التعليقات في PR

# إذا تمت الموافقة:
# 1. يمكنك دمج الـ PR
# في GitHub: "Squash and Merge"

# 2. أو محلياً:
git checkout develop
git pull origin develop
git merge feature/analytics-page
git push origin develop

# 3. احذف الفرع المحلي والبعيد
git branch -d feature/analytics-page
git push origin --delete feature/analytics-page
```

---

## 🚀 النشر (Deployment)

### النشر على Production

```bash
# 1. تأكد من أن كل شيء جاهز
git status
# يجب أن يكون clean

# 2. قم بـ Tag
git tag -a v1.0.0 -m "Release version 1.0.0"
git push origin v1.0.0

# 3. ابدأ بناء Production
docker-compose -f docker-compose.yml build

# 4. دفع على Server
docker-compose -f docker-compose.yml push

# 5. تحديث على Server (SSH)
ssh user@production-server
cd /app/tadaol
docker-compose -f docker-compose.yml pull
docker-compose -f docker-compose.yml up -d
```

### فحوصات ما قبل النشر

```bash
# 1. اختبارات شاملة
npm run build
npm test -- --coverage
dotnet test --collect:"XPlat Code Coverage"

# 2. Security scan
npm audit
dotnet list package --vulnerable

# 3. Performance benchmark
npm run build:analyze
ab -n 1000 -c 10 https://staging.tadaol.com/

# 4. Manual testing
# اختبر على production-like environment
```

### Rollback

```bash
# إذا حدث خطأ:
docker-compose -f docker-compose.yml stop
git checkout v1.0.0  # الإصدار السابق
docker-compose -f docker-compose.yml up -d

# أو:
docker-compose -f docker-compose.yml pull v0.9.0
docker-compose -f docker-compose.yml up -d
```

---

## 📊 المراقبة (Monitoring)

### الفحوصات اليومية

```bash
# 1. صحة الخدمات
curl https://api.tadaol.com/health
curl https://tadaol.com/health

# 2. الأداء
# افتح Grafana
open https://grafana.tadaol.com

# 3. الأخطاء
# افتح Sentry
open https://sentry.tadaol.com

# 4. السجلات
# افتح Seq
open https://seq.tadaol.com
```

### المقاييس الهامة

```
Frontend:
- Page Load Time < 3 seconds
- Time to Interactive < 5 seconds
- Lighthouse Score > 80

Backend:
- Response Time < 200ms
- Error Rate < 0.1%
- Uptime > 99.9%

Database:
- Query Time < 100ms
- Connection Pool Utilization < 80%
- Backup Status: OK
```

### التنبيهات

```
تم تفعيل التنبيهات التالية:
- CPU Usage > 80%
- Memory Usage > 85%
- Error Rate > 1%
- Response Time > 500ms
- Uptime < 99%

يتم إرسال البريد الإلكتروني إلى:
ops-team@tadaol.com
```

---

## 📋 Checklist سير العمل

### قبل البدء
- [ ] تحديث القاعدة من origin/develop
- [ ] تثبيت التبعيات الجديدة
- [ ] البيئة تعمل بنجاح

### خلال التطوير
- [ ] كود نظيف بدون أخطاء linting
- [ ] اختبارات تغطي الحالات الجديدة
- [ ] توثيق محدث

### قبل الـ Push
- [ ] جميع الاختبارات تمر
- [ ] لا توجد أخطاء في Build
- [ ] Commits واضحة مع رسائل جيدة

### قبل المراجعة
- [ ] PR description واضح
- [ ] Screenshots إن أمكن
- [ ] الـ base branch صحيح (develop)

### قبل النشر
- [ ] approved من فريق المراجعة
- [ ] جميع الاختبارات تمر على CI/CD
- [ ] لا توجد نقاط تحذير

---

## 🎓 أفضل الممارسات

### Commits

```bash
# ✅ جيد
git commit -m "feat: add user authentication with JWT"
git commit -m "fix: resolve race condition in order processing"
git commit -m "docs: update API documentation"

# ❌ سيء
git commit -m "fixed stuff"
git commit -m "updates"
git commit -m "wip"
```

### Branches

```bash
# ✅ جيد
feature/user-authentication
feature/trading-orders-optimization
bugfix/dashboard-loading-issue

# ❌ سيء
feature1
my-feature
WIP-stuff
```

### PRs

```bash
# ✅ جيد
الوصف واضح
اختبارات مرفقة
Screenshots إن أمكن
Related Issues موثقة

# ❌ سيء
لا توجد وصف
بدون اختبارات
بدون screenshots
```

---

## 🆘 الدعم والمساعدة

```
مشاكل شائعة:
1. "tests failing" -> اقرأ الخطأ بعناية
2. "API not responding" -> تحقق من الخدمات
3. "build errors" -> نظف وأعد البناء

متاح:
- Documentation: docs/
- Issues: GitHub Issues
- Slack: #development channel
- Email: dev-team@tadaol.com
```

---

**🎉 الآن أنت متقن لسير العمل الكامل!**

*استمر في التطوير بثقة*
