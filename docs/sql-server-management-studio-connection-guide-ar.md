# دليل الاتصال بـ SQL Server Management Studio 20
## TADAOL LocalDB Connection Guide

### 📋 معلومات الاتصال بقاعدة البيانات

**Server Name:** `(localdb)\mssqllocaldb`
**Database Name:** `TadaolTradingDB`
**Authentication:** `Windows Authentication`

---

### 🔑 خطوات الاتصال بـ SQL Server Management Studio:

#### 1. فتح SQL Server Management Studio 20
- افتح SQL Server Management Studio من قائمة Start
- انتظر حتى يتحمل بالكامل

#### 2. اختيار Server Type
- في شاشة **Connect to Server**
- **Server type:** اختر `Database Engine`
- **Server name:** اكتب `(localdb)\mssqllocaldb`
- **Authentication:** اختر `Windows Authentication`

#### 3. الاتصال بالـ Server
- انقر على زر **Connect**
- انتظر حتى يتم الاتصال بـ LocalDB

#### 4. اختيار قاعدة البيانات
- بعد الاتصال، ستجد قاعدة البيانات `TadaolTradingDB` في **Object Explorer**
- انقر على علامة الجمع (+) بجوار **Databases**
- ستجد `TadaolTradingDB` في القائمة

---

### 🗄️ معلومات الجداول الموجودة:

قاعدة البيانات `TadaolTradingDB` تحتوي على الجداول التالية:

#### Core Entities:
- `Tenants` - معلومات المستأجرين
- `Users` - معلومات المستخدمين
- `Accounts` - معلومات الحسابات
- `Orders` - معلومات الأوامر
- `Trades` - معلومات الصفقات
- `Positions` - معلومات المراكز
- `AiActions` - إجراءات الذكاء الاصطناعي
- `TradeAudits` - سجل تدقيق الصفقات
- `MarketData` - بيانات السوق

#### Configuration Entities:
- `SystemDefaults` - إعدادات النظام الافتراضية
- `TradingLevels` - مستويات التداول (10 مستويات)
- `StrategySettings` - إعدادات الاستراتيجيات
- `IndicatorSettings` - إعدادات المؤشرات
- `PairSelectionSettings` - إعدادات اختيار الأزواج
- `DataProviderSettings` - إعدادات مزود البيانات
- `NewsDetectorSettings` - إعدادات كاشف الأخبار

---

### 🔍 كيفية التحقق من الجداول:

#### 1. عرض الجداول
```sql
-- عرض جميع الجداول
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;
```

#### 2. عرض بيانات جدول معين
```sql
-- عرض بيانات المستخدمين
SELECT TOP 10 * FROM Users;

-- عرض بيانات الحسابات
SELECT TOP 10 * FROM Accounts;

-- عرض بيانات الأوامر
SELECT TOP 10 * FROM Orders;
```

#### 3. التحقق من عدد السجلات
```sql
-- عدد المستخدمين
SELECT COUNT(*) AS UserCount FROM Users;

-- عدد الحسابات
SELECT COUNT(*) AS AccountCount FROM Accounts;

-- عدد الأوامر
SELECT COUNT(*) AS OrderCount FROM Orders;
```

---

### 🛠️ أدوات مفيدة:

#### 1. Query Window
- افتح نافذة استعلام جديدة: `File > New > Query with Current Connection`
- يمكنك كتابة استعلامات SQL مباشرة

#### 2. Object Explorer Details
- انقر بزر الماوس الأيمن على أي جدول
- اختر `Script Table as > SELECT To > New Query Window`
- سيتم عرض محتويات الجدول تلقائياً

#### 3. Properties Window
- حدد جدول أو قاعدة بيانات
- انقر على `F4` أو `View > Properties Window`
- يعرض خصائص ومعلومات الكائن المحدد

---

### 📊 استعلامات مفيدة للتداول:

#### 1. عرض إحصائيات المستخدمين
```sql
SELECT 
    u.Email,
    u.FirstName,
    u.LastName,
    u.CreatedAt,
    COUNT(a.Id) AS AccountCount
FROM Users u
LEFT JOIN Accounts a ON u.Id = a.UserId
GROUP BY u.Id, u.Email, u.FirstName, u.LastName, u.CreatedAt;
```

#### 2. عرض الأوامر النشطة
```sql
SELECT 
    o.Id,
    o.Type,
    o.Status,
    o.Price,
    o.Quantity,
    o.CreatedAt,
    acc.Name AS AccountName
FROM Orders o
JOIN Accounts acc ON o.AccountId = acc.Id
WHERE o.Status IN ('Pending', 'Executed')
ORDER BY o.CreatedAt DESC;
```

#### 3. عرض مستويات التداول
```sql
SELECT 
    tl.Id,
    tl.LevelName,
    tl.LevelNumber,
    tl.RiskPercentage,
    tl.MaxDailyTrades,
    tl.IsActive
FROM TradingLevels tl
ORDER BY tl.LevelNumber;
```

---

### 🔧 استكشاف الأخطاء الشائعة:

#### 1. LocalDB not found
**المشكلة:** لا يمكن العثور على `(localdb)\mssqllocaldb`
**الحل:**
- تأكد من تثبيت SQL Server Express LocalDB
- أعد تشغيل Visual Studio لإنشاء LocalDB تلقائياً

#### 2. Access denied
**المشكلة:** خطأ في المصادقة
**الحل:**
- استخدم Windows Authentication (الافتراضي)
- تأكد من صلاحياتك كـ Administrator

#### 3. Database not found
**المشكلة:** قاعدة البيانات `TadaolTradingDB` غير موجودة
**الحل:**
- شغل مرة أخرى أمر: `dotnet ef database update`
- تحقق من ملفات الهجرة في `src/Tadaol.Infrastructure/Migrations`

---

### 📱️ معلومات إضافية:

#### Connection String Format:
```
Data Source=(localdb)\mssqllocaldb;Initial Catalog=TadaolTradingDB;Integrated Security=True;TrustServerCertificate=True
```

#### EF Core Configuration:
- **Provider:** Microsoft.EntityFrameworkCore.SqlServer
- **Engine:** SQL Server LocalDB
- **Migration Applied:** InitialCreateLocalDB
- **Migration Date:** 2025-11-14 19:40:14 UTC

---

### 🚀 خطوات التالية:

1. **الاتصال:** استخدم المعلومات أعلاه للاتصال بـ SSMS
2. **التحقق:** استعرض الجداول والبيانات للتأكد من الهجرة
3. **الاختبار:** قم ببعض الاستعلامات للتأكد من صحة البيانات
4. **التطوير:** استخدم SSMS لتطوير الاستعلامات المطلوبة

---

### 📞 الدعم الفني:

إذا واجهت أي مشاكل في الاتصال:
1. تأكد من تثبيت SQL Server Express LocalDB
2. تحقق من صلاحيات Windows
3. شغل الأمر التالي لإعادة إنشاء قاعدة البيانات:
   ```bash
   cd src/Tadaol.Infrastructure
   dotnet ef database update --startup-project ../Tadaol.API
   ```

**ملاحظة:** قاعدة البيانات LocalDB يتم إنشاؤها تلقائياً عند تشغيل التطبيق لأول مرة.
