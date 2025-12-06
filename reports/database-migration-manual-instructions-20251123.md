# تعليمات تطبيق هجرة قاعدة بيانات TADAOL v5.0 يدوياً
**التاريخ:** 2025-11-23 01:32 UTC  
**الحالة:** 🔄 جاهزة للتطبيق اليدوي

## 📋 الوضع الحالي

بناءً على معلومات المستخدم، قاعدة البيانات الحالية تحتوي على:
- ✅ `__efmigrationshistory` (جدول تتبع الهجرات)
- ✅ `tenants` (جدول المستأجرين)
- ✅ `users` (جدول المستخدمين)
- ✅ `accounts` (جدول الحسابات)
- ⚠️ **المجموع: 3 جداول فقط من 19 جدولاً مطلوباً**

## 🎯 الهدف النهائي

نحتاج لتطبيق **16 جدولاً إضافياً** مع جميع البيانات الأساسية:
1. `TradingLevels` - مستويات التداول
2. `Orders` - الأوامر
3. `Trades` - الصفقات
4. `Positions` - المراكز
5. `MarketData` - بيانات السوق
6. `AiActions` - إجراءات الذكاء الاصطناعي
7. `TradeAudits` - تدقيق الصفقات
8. `SystemDefaults` - الإعدادات الافتراضية
9. `StrategySettings` - إعدادات الاستراتيجيات
10. `IndicatorSettings` - إعدادات المؤشرات
11. `PairSelectionSettings` - إعدادات اختيار الأزواج
12. `DataProviderSettings` - إعدادات مزود البيانات
13. `NewsDetectorSettings` - إعدادات كاشف الأخبار
14. `Strategies` - الاستراتيجيات
15. `PortfolioStrategies` - استراتيجيات المحافظ
16. `AiModelPerformanceLogs` - سجل أداء النماذج

## 🛠️ الملفات الجاهزة

### 1. SQL Script الرئيسي
**المسار:** `apply-migration.sql`
- يحتوي على جميع 19 جدولاً
- يتضمن جميع العلاقات والفهارس
- يحتوي على البيانات الأساسية المطلوبة

### 2. سكربتات الأتمتة (للاستخدام اليدوي)
- `scripts/apply-migration-direct.ps1` - PowerShell script
- `scripts/apply-migration-direct.bat` - Batch file

## 🚀 طرق التطبيق الممكنة

### الطريقة 1: عبر Docker CLI (موصى بها)
```bash
# التحقق من containers
docker ps

# تطبيق الهجرة
docker exec -i postgres_container psql -U postgres -d tadaol_db < apply-migration.sql

# أو إذا كان اسم container مختلف
docker exec -i tadaol-db psql -U postgres -d tadaol_db < apply-migration.sql
```

### الطريقة 2: عبر PowerShell
```powershell
# تشغيل السكربت المباشر
powershell -ExecutionPolicy Bypass -File scripts/apply-migration-direct.ps1
```

### الطريقة 3: عبر Batch File
```cmd
# تشغيل الملف التنفيذي
scripts\apply-migration-direct.bat
```

### الطريقة 4: عبر psql مباشرة
```bash
# إذا كان PostgreSQL مثبتاً محلياً
psql -h localhost -p 5432 -U postgres -d tadaol_db -f apply-migration.sql
```

### الطريقة 5: عبر Adminer (Web Interface)
1. فتح `http://localhost:8080` في المتصفح
2. تسجيل الدخول:
   - Server: postgres
   - Username: postgres
   - Password: 12345
   - Database: tadaol_db
3. اختيار "SQL command"
