# 🧪 دليل الاختبار الفعلي - المهمة 12.0

## 📌 مقدمة

هذا الدليل يوضح كيفية تنفيذ اختبارات فعلية لجميع endpoints المهمة 12.0.

**المتطلبات**:
- ✅ Windows PowerShell 5.1 أو أحدث
- ✅ .NET 9.0 SDK
- ✅ SQL Server Express
- ✅ التطبيق مشغل على http://localhost:7002

---

## 🚀 الخطوة 1: تشغيل التطبيق

### 1.1 فتح PowerShell (كمسؤول)

```powershell
# فتح PowerShell الجديد
Start-Process powershell -Verb RunAs
```

### 1.2 الانتقال إلى مجلد المشروع

```powershell
cd C:\TADAOL-Conversion\src\Tadaol.API
```

### 1.3 تعيين متغيرات البيئة

```powershell
$env:ASPNETCORE_ENVIRONMENT = "Development"
$env:ASPNETCORE_URLS = "http://127.0.0.1:7002"
```

### 1.4 تشغيل التطبيق

```powershell
# الطريقة 1: من الـ DLL المبني
dotnet bin/Debug/net9.0/Tadaol.API.dll

# أو الطريقة 2: من الكود المصدري
cd C:\TADAOL-Conversion
dotnet run --project src/Tadaol.API/Tadaol.API.csproj --no-build
```

### 1.5 التحقق من البدء الناجح

يجب أن تراى:
```
info: Microsoft.Hosting.Lifetime[14]
      Now listening on: http://127.0.0.1:7002
info: Microsoft.Hosting.Lifetime[0]
      Application started. Press Ctrl+C to shut down.
```

---

## 🧪 الخطوة 2: اختبار Health Check

### 2.1 فتح PowerShell جديد (للاختبار)

```powershell
# انتظر 2 ثانية للتأكد من بدء التطبيق
Start-Sleep -Seconds 2
```

### 2.2 اختبار Health Live

```powershell
$response = Invoke-WebRequest -Uri "http://127.0.0.1:7002/health/live" -Method GET
Write-Host "✅ Health Live: Status $($response.StatusCode)"
```

**النتيجة المتوقعة**:
```
✅ Health Live: Status 200
```

### 2.3 اختبار Health Ready

```powershell
$response = Invoke-WebRequest -Uri "http://127.0.0.1:7002/health/ready" -Method GET
Write-Host "✅ Health Ready: Status $($response.StatusCode)"
```

**النتيجة المتوقعة**:
```
✅ Health Ready: Status 200
```

---

## 🧪 الخطوة 3: اختبار Analytics Endpoint

### 3.1 الاستدعاء البسيط

```powershell
$response = Invoke-WebRequest -Uri "http://127.0.0.1:7002/api/v1.0/Risk/analytics" `
    -Method GET `
    -Headers @{"Accept" = "application/json"}

Write-Host "✅ Status: $($response.StatusCode)"
```

### 3.2 الحصول على البيانات

```powershell
$data = $response.Content | ConvertFrom-Json

Write-Host ""
Write-Host "📊 Analytics Results:"
Write-Host "  - Accuracy: $($data.accuracy)%"
Write-Host "  - Win Rate: $($data.winRate)%"
Write-Host "  - Total Trades: $($data.totalTrades)"
Write-Host "  - Avg Daily Return: $($data.avgDailyReturn)"
Write-Host "  - Max Drawdown: $($data.maxDrawdown)"
Write-Host "  - Timestamp: $($data.timestamp)"
```

**النتيجة المتوقعة**:
```
✅ Status: 200

📊 Analytics Results:
  - Accuracy: 65.5%
  - Win Rate: 65.5%
  - Total Trades: 30
  - Avg Daily Return: 125.42
  - Max Drawdown: 950.33
  - Timestamp: 2025-11-30T23:50:00Z
```

### 3.3 عرض الاستجابة الكاملة

```powershell
Write-Host ""
Write-Host "📋 Full Response:"
Write-Host ($data | ConvertTo-Json -Depth 10)
```

---

## 🧪 الخطوة 4: اختبار Admin Endpoint (Signal Processing)

### ⚠️ ملاحظة مهمة

هذا الـ endpoint يتطلب:
- `[Authorize(Roles = "Admin")]` - يحتاج JWT Token
- أو حسابات مُختبرة في قاعدة البيانات

### 4.1 محاولة الوصول بدون Token (سيفشل)

```powershell
try {
    $response = Invoke-WebRequest -Uri "http://127.0.0.1:7002/api/admin/trigger-process-signals" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -ErrorAction Stop
    Write-Host "✅ Response: $($response.StatusCode)"
}
catch [System.Net.WebException] {
    $code = $_.Exception.Response.StatusCode.Value__
    Write-Host "❌ Expected Error: Status $code (Unauthorized)"
    Write-Host "   Reason: Requires Admin Role Authentication"
}
```

**النتيجة المتوقعة**:
```
❌ Expected Error: Status 401 (Unauthorized)
   Reason: Requires Admin Role Authentication
```

### 4.2 الحصول على Token (إن لزم)

أولاً، ستحتاج إلى تسجيل الدخول:

```powershell
# 1. إنشاء حساب اختبار
$loginData = @{
    email = "admin@test.com"
    password = "AdminPassword123!"
} | ConvertTo-Json

$loginResponse = Invoke-WebRequest -Uri "http://127.0.0.1:7002/api/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body $loginData

$token = ($loginResponse.Content | ConvertFrom-Json).token
Write-Host "Token: $token"
```

### 4.3 استخدام Token

```powershell
$response = Invoke-WebRequest -Uri "http://127.0.0.1:7002/api/admin/trigger-process-signals" `
    -Method POST `
    -Headers @{
        "Authorization" = "Bearer $token"
        "Content-Type" = "application/json"
    }

Write-Host "✅ Signal Processing: Status $($response.StatusCode)"
$result = $response.Content | ConvertFrom-Json
Write-Host "Message: $($result.message)"
Write-Host "Timestamp: $($result.timestamp)"
```

**النتيجة المتوقعة** (إذا نجح):
```
✅ Signal Processing: Status 200
Message: Signal processing triggered successfully
Timestamp: 2025-11-30T23:50:00Z
```

---

## 🧪 الخطوة 5: اختبار شامل باستخدام السكريبت

### 5.1 استخدام السكريبت المُعد

```powershell
cd C:\TADAOL-Conversion
powershell -ExecutionPolicy Bypass -File test_task_12.ps1
```

**المخرجات المتوقعة**:
```
========================================
المهمة 12.0: اختبار الوظائف المتقدمة
========================================

1️⃣ اختبار Health Check...
✅ Health Check: Status Code 200

2️⃣ اختبار Swagger UI...
✅ Swagger UI: Status Code 200

3️⃣ اختبار Risk Analytics Endpoint...
✅ Risk Analytics: Status Code 200
   - Accuracy: 65.5%
   - Total Trades: 30
   - Win Rate: 65.5%
   - Avg Daily Return: 125.42
   - Max Drawdown: 950.33

4️⃣ محاولة اختبار Admin Endpoint...
⚠️ Admin Endpoint: Status Code 401 (متوقع - يحتاج Token)

========================================
✅ انتهى الاختبار
========================================
```

---

## 🔧 الخطوة 6: اختبار البيانات (Optional)

### 6.1 إدراج بيانات اختبار في قاعدة البيانات

```sql
-- 1. إدراج Tenant
INSERT INTO Tenants (Id, Name, Description, IsActive, CreatedAt)
VALUES (NEWID(), 'Test Tenant', 'For Testing', 1, GETUTCDATE())

-- 2. إدراج User مع AiConsent
INSERT INTO Users (Id, TenantId, UserName, Email, AiConsent, EmailConfirmed, PhoneNumberConfirmed, TwoFactorEnabled, LockoutEnabled, AccessFailedCount, SecurityStamp, ConcurrencyStamp, PasswordHash, NormalizedEmail, NormalizedUserName, CreatedAt)
VALUES (NEWID(), (SELECT TOP 1 Id FROM Tenants), 'testuser', 'test@test.com', 1, 1, 1, 0, 0, 0, '', '', '', '', '', GETUTCDATE())

-- 3. إدراج Account مع AiConsent
INSERT INTO Accounts (Id, TenantId, UserId, AccountNumber, Balance, Currency, AiConsent, AccountType, CreatedAt)
VALUES (NEWID(), (SELECT TOP 1 Id FROM Tenants), (SELECT TOP 1 Id FROM Users), 'ACC123', 10000, 'USDT', 1, 'Trading', GETUTCDATE())
```

### 6.2 التحقق من البيانات

```sql
-- التحقق من الـ AiConsent
SELECT Id, Email, AiConsent FROM Users WHERE Email = 'test@test.com'
SELECT Id, AccountNumber, AiConsent FROM Accounts WHERE AiConsent = 1
```

---

## 📝 جدول نتائج الاختبار

أنشئ جدول لتسجيل النتائج:

| الاختبار | URL | الحالة | الرد | الملاحظات |
|--------|-----|--------|------|----------|
| Health Live | /health/live | ✅ | 200 | سريع جداً |
| Health Ready | /health/ready | ✅ | 200 | سريع جداً |
| Analytics | /api/v1.0/Risk/analytics | ✅ | 200 | تم استرجاع البيانات |
| Admin Signal | /api/admin/trigger-process-signals | ❌ | 401 | يحتاج Token |

---

## 🐛 استكشاف الأخطاء

### المشكلة: "Unable to connect to the remote server"

**السبب المحتمل**:
- التطبيق غير مشغل
- المنفذ مختلف
- جدار ناري

**الحل**:
```powershell
# 1. تحقق من التطبيق المشغل
Get-Process -Name dotnet

# 2. تحقق من المنفذ
Get-NetTCPConnection -LocalPort 7002 -ErrorAction SilentlyContinue

# 3. جرب localhost بدلاً من 127.0.0.1
Invoke-WebRequest -Uri "http://localhost:7002/health/live"
```

### المشكلة: "Database connection failed"

**السبب المحتمل**:
- اسم قاعدة البيانات خاطئ
- SQL Server لم يبدأ
- بيانات الاتصال خاطئة

**الحل**:
```powershell
# تحقق من قاعدة البيانات
sqlcmd -S "localhost\SQLEXPRESS" -Q "SELECT name FROM sys.databases WHERE name LIKE 'tadaol%'"

# يجب أن ترى:
# tadaol_db
```

### المشكلة: "401 Unauthorized"

**السبب**: لا توجد بيانات اعتماد صحيحة

**الحل**: 
- أدرج بيانات اختبار أولاً
- احصل على token صحيح
- أضف Authorization header

---

## ✅ قائمة التحقق قبل الإطلاق

```
□ التطبيق يبدأ بدون أخطاء
□ Health Check يعيد 200
□ Analytics endpoint يعيد 200
□ Analytics endpoint يعيد JSON صحيح
□ جميع المؤشرات موجودة (accuracy, winRate, etc)
□ قاعدة البيانات متصل بنجاح
□ لا توجد أخطاء في السجلات (logs)
□ الأداء جيد (response time < 100ms)
```

---

## 🎯 الخطوة التالية

بعد نجاح الاختبارات:

1. ✅ **تسجيل النتائج**
   - احفظ المخرجات
   - احفظ الصور (screenshots)
   - وثّق أي ملاحظات

2. ⏳ **اختبارات متقدمة**
   - اختبار الأداء (load testing)
   - اختبار الأمان (security testing)
   - اختبار التكامل (integration testing)

3. ⏳ **نشر الإنتاج**
   - تحديث قاعدة البيانات
   - تحديث الشهادات
   - تفعيل المراقبة

---

**تاريخ الإعداد**: 2025-11-30 00:00:00 UTC  
**الحالة**: ✅ جاهز للاختبار  
**المستوى**: متقدم - يتطلب معرفة بـ .NET و PowerShell

