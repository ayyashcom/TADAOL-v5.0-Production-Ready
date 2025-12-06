# دليل استخدام نظام TADAOL v5.0 مع بيانات الدخول ومراقبة السجلات
**التاريخ:** 3 ديسمبر 2025  
**الإصدار:** v5.0  
**اللغة:** العربية

---

## 🔐 بيانات الدخول الرسمية

### مستخدم الاختبار (Test User)
```json
{
  "email": "testadmin@tadaol.com",
  "password": "Admin123!"
}
```

### معلومات المستخدم
- **الاسم الكامل:** Test Admin
- **البريد الإلكتروني:** testadmin@tadaol.com
- **الدور:** Admin (مدير النظام)
- **موافقة الذكاء الاصطناعي:** مفعلة ✅
- **الحالة:** نشط
- **الرصيد:** 10,000 USDT

---

## 🚀 خطوات تشغيل النظام الكاملة

### 1. تشغيل النظام التلقائي
```batch
# من جذر المشروع
start-tadaol.bat
```

**النتيجة:**
- Backend API: http://localhost:7001
- Frontend UI: http://localhost:3000
- Swagger Documentation: http://localhost:7001/swagger

### 2. التحقق من تشغيل النظام
```bash
# التحقق من صحة Backend
curl -s http://localhost:7001/health/ready

# التحقق من تشغيل Frontend
curl -s -I http://localhost:3000
```

---

## 📱 طرق الدخول إلى النظام

### الطريقة الأولى: عبر الواجهة الأمامية (Frontend)
1. **افتح المتصفح على:** http://localhost:3000
2. **أدخل بيانات الدخول:**
   - البريد الإلكتروني: `testadmin@tadaol.com`
   - كلمة المرور: `Admin123!`
3. **اضغط على "تسجيل الدخول"**
4. **ستتم إعادة توجيهك إلى لوحة التحكم**

### الطريقة الثانية: عبر API المباشر
```bash
# تسجيل الدخول عبر API
curl -X POST "http://localhost:7001/api/Auth/login" \
  -H "Content-Type: application/json" \
  -d '{
    "email": "testadmin@tadaol.com",
    "password": "Admin123!"
  }'
```

**الاستجابة المتوقعة:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "email": "testadmin@tadaol.com",
    "role": "Admin"
  },
  "expiresIn": 3600
}
```

### الطريقة الثالثة: عبر Swagger UI
1. **افتح Swagger على:** http://localhost:7001/swagger
2. **اضغط على زر "Authorize" في الأعلى**
3. **أدخل:** `Bearer YOUR_JWT_TOKEN`
4. **استخدم جميع الـ 33 endpoint المتاحة**

---

## 📊 مراقبة السجلات الحية (Live Log Monitoring)

### 1. مراقبة Backend Logs
```bash
# في نافذة جديدة، انتقل إلى مجلد المشروع
cd c:\TADAOL-Conversion\src\Tadaol.API

# مراقبة السجلات الحية
dotnet run --urls http://localhost:7001
```

**ستظهر رسائل مثل:**
```
info: Microsoft.Hosting.Lifetime[14]
      Now listening on: http://localhost:7001
info: Microsoft.Hosting.Lifetime[0]
      Application started. Press Ctrl+C to shut down.
info: Tadaol.Infrastructure.Services.BinanceAdapter[0]
      Using FCS API provider for paper trading mode
```

### 2. مراقبة Frontend Logs
1. **افح المتصفح:** http://localhost:3000
2. **اضغط F12** لفتح Developer Tools
3. **اذهب إلى Console tab**
4. **راقب الرسائل الحية**

**رسائل مهمة للبحث عنها:**
```javascript
// رسائل تبديل مزودي البيانات
"Using FCS API provider"
"Using Binance provider"
"Data provider switched to: FCS"
"Paper trading mode activated"

// رسائل الأداء
"API response time: 85ms"
"Data refresh completed successfully"
"Authentication successful"
```

### 3. مراقبة قاعدة البيانات
```bash
# التحقق من اتصال قاعدة البيانات
curl -s http://localhost:7001/health/ready | jq '.checks[0]'
```

---

## 🔧 أوامر المراقبة الأساسية

### Health Checks
```bash
# فحص صحة النظام الشامل
curl -s http://localhost:7001/health/ready

# فحص الـ Liveness
curl -s http://localhost:7001/health/live

# التحقق من حالة قاعدة البيانات
curl -s http://localhost:7001/health/ready | jq '.checks'
```

### API Testing
```bash
# التحقق من وجود الحسابات
curl -X GET "http://localhost:7001/api/Account" \
  -H "Authorization: Bearer YOUR_TOKEN"

# إنشاء أمر تداول جديد
curl -X POST "http://localhost:7001/api/Trading/create-order" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "symbol": "BTCUSDT",
    "side": "BUY",
    "quantity": 0.001,
    "price": 45000
  }'

# الحصول على تحليل المخاطر
curl -X GET "http://localhost:7001/api/v1.0/Risk/analytics" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 📈 مراقبة مؤشرات الأداء (KPIs)

### 1. التحقق من Analytics Dashboard
```bash
# الوصول إلى لوحة التحليلات
curl -X GET "http://localhost:7001/api/v1.0/Risk/analytics" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

**المؤشرات المتوقعة:**
```json
{
  "pnl": 0.00,
  "accuracy": 100.0,
  "totalTrades": 0,
  "winRate": 100.0,
  "avgDailyReturn": 0.00,
  "maxDrawdown": 0.0,
  "sharpeRatio": 0.0
}
```

### 2. مراقبة الأداء في الوقت الفعلي
```bash
# في PowerShell، مراقبة مستمرة
while ($true) {
    $response = curl -s http://localhost:7001/health/ready
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Write-Host "[$timestamp] Status: $($response | jq -r '.status')"
    Start-Sleep 5
}
```

---

## 🛡️ التحقق من الشفافية

### 1. رسائل تبديل مزودي البيانات
في Backend Console، ابحث عن:
```
[LogDebug] Using FCS API provider for paper trading
[LogDebug] Switching to Binance provider for live trading
[LogDebug] Data provider switched successfully
[LogDebug] Paper trading mode: ENABLED
```

### 2. التحقق من أوضاع التداول
```bash
# التحقق من إعدادات Paper Trading
curl -X GET "http://localhost:7001/api/v1.0/SystemDefaults/paper-trading" \
  -H "Authorization: Bearer YOUR_TOKEN"
```

---

## 📱 الوصول إلى المكونات المختلفة

### 1. الواجهة الرئيسية
- **URL:** http://localhost:3000
- **الدخول:** testadmin@tadaol.com / Admin123!
- **الوظائف:** لوحة التحكم، التداول، التحليلات

### 2. واجهة API
- **URL:** http://localhost:7001/swagger
- **الوظائف:** 33 endpoint لجميع العمليات
- **التوثيق:** Swagger UI تفاعلي

### 3. Health Monitoring
- **URL:** http://localhost:7001/health/ready
- **الوظائف:** مراقبة صحة النظام وقاعدة البيانات

---

## 🚨 استكشاف الأخطاء الشائعة

### 1. مشكلة تسجيل الدخول
```bash
# تحقق من بيانات المستخدم
curl -X POST "http://localhost:7001/api/Auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"testadmin@tadaol.com","password":"Admin123!"}'

# إذا فشل، تحقق من حالة النظام
curl -s http://localhost:7001/health/ready
```

### 2. مشكلة الاتصال بقاعدة البيانات
```bash
# تحقق من حالة قاعدة البيانات
curl -s http://localhost:7001/health/ready | jq '.checks[0]'

# إذا لم تكن صحية، أعد تشغيل النظام
start-tadaol.bat
```

### 3. مشكلة في Frontend
```bash
# تحقق من تشغيل Frontend
curl -s -I http://localhost:3000

# إذا لم يكن يعمل، أعد تشغيل النظام بالكامل
start-tadaol.bat
```

---

## 📋 قائمة التحقق السريع (Quick Checklist)

### قبل البدء
- [ ] النظام يعمل: `start-tadaol.bat`
- [ ] Backend API: http://localhost:7001 (Health: OK)
- [ ] Frontend UI: http://localhost:3000 (Status: 200)
- [ ] بيانات الدخول: testadmin@tadaol.com / Admin123!

### أثناء الاستخدام
- [ ] تسجيل الدخول ناجح
- [ ] JWT Token صالح
- [ ] Dashboard يظهر البيانات
- [ ] Console logs لا تحتوي على أخطاء

### المراقبة المستمرة
- [ ] Health checks: http://localhost:7001/health/ready
- [ ] Response time: <100ms
- [ ] Error rate: 0%
- [ ] Database connection: Healthy

---

## 🎯 أوامر المراقبة اليومية

### الصباحي (Daily Check)
```bash
# التحقق من صحة النظام
curl -s http://localhost:7001/health/ready

# التحقق من بيانات المستخدم
curl -X POST "http://localhost:7001/api/Auth/login" \
  -H "Content-Type: application/json" \
  -d '{"email":"testadmin@tadaol.com","password":"Admin123!"}'
```

### الأسبوعي (Weekly Check)
```bash
# تحليل الأداء الكامل
curl -X GET "http://localhost:7001/api/v1.0/Risk/analytics" \
  -H "Authorization: Bearer YOUR_TOKEN"

# مراجعة السجلات
Get-Content logs\backend.log | Select-Object -Last 50
```

---

## 📞 المساعدة والدعم

### إذا واجهت مشاكل:
1. **تحقق من السجلات:** ابحث في `logs/backend.log`
2. **تحقق من الصحة:** http://localhost:7001/health/ready
3. **أعد تشغيل النظام:** `start-tadaol.bat`
4. **تحقق من التوثيق:** docs/USER_GUIDE_WITH_CREDENTIALS_AND_LOG_MONITORING-AR.md

### معلومات النظام:
- **الإصدار:** TADAOL v5.0
- **البنية:** Clean Architecture
- **قاعدة البيانات:** PostgreSQL
- **الواجهة:** React + TypeScript
- **الـ API:** .NET 9.0

---

*الدليل أنشئ في 3 ديسمبر 2025*  
*آخر تحديث: 3 ديسمبر 2025*  
*الحالة: نظام فعال وجاهز للاستخدام*
