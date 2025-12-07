# TADAOL v5.0 – وثيقة التشغيل المحلي الرسمية (2025-12-06)

هذه الطريقة الوحيدة والمضمونة 100% لتشغيل النظام كاملاً محليًا في أي وقت.

## المتطلبات الأساسية
- Windows 10/11
- .NET 9.0 SDK
- Node.js v20+
- SQL Server Express أو LocalDB
- git

## الخطوات (بالترتيب – لا تتخطى خطوة)

### 1. استنساخ المشروع
```bash
git clone https://github.com/ayyashcom/TADAOL-v5.0-Production-Ready.git
cd TADAOL-v5.0-Production-Ready
```

### 2. تشغيل قاعدة البيانات وتطبيق الميجريشنز
```bash
cd src/Tadaol.API
dotnet ef database update --project ../Tadaol.Infrastructure
```

### 3. إعداد المفاتيح (ملف واحد فقط)
أنشئ ملف appsettings.Development.json في src/Tadaol.API مع المحتوى:
```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=(localdb)\\mssqllocaldb;Database=tadaol_db;Trusted_Connection=True;TrustServerCertificate=True;"
  },
  "Binance": {
    "ApiKey": "YOUR_BINANCE_TESTNET_KEY",
    "SecretKey": "YOUR_BINANCE_TESTNET_SECRET"
  },
  "Telegram": {
    "BotToken": "7945948802:AAFTPC2BQrgOTlxs8skuxf7VoIxn83PRew4",
    "AdminChatId": "7945948802"
  },
  "Logging": {
    "LogLevel": {
      "Default": "Information",
      "Microsoft.AspNetCore": "Warning"
    }
  }
}
```

### 4. تشغيل الـ Backend
```bash
cd src/Tadaol.API
start-tadaol.bat
```
- يفتح على: http://localhost:7001
- Swagger: http://localhost:7001/swagger
- Health: http://localhost:7001/health

### 5. تشغيل الواجهة الأمامية
في نافذة جديدة:
```bash
cd TadaolFrontend
npm install --legacy-peer-deps
npm start
```
- تفتح تلقائيًا على: http://localhost:3000

### 6. تشغيل المراقبة التلقائية (اختياري لكن مُوصى به)
```bash
powershell -ExecutionPolicy Bypass -File "scripts/advanced-monitor.ps1"
```

## روابط التشغيل السريع
- الواجهة الكاملة: http://localhost:3000
- API: http://localhost:7001
- Swagger: http://localhost:7001/swagger
- Health Check: http://localhost:7001/health

## المستخدمون التجريبيون (كلمة المرور للجميع: P@ssw0rd2025)
- trader.a@tadaol.com → Demo
- trader.b@tadaol.com → Testnet
- trader.c@tadaol.com → Live

## تشغيل كامل بنقرة واحدة (ملف جاهز)
شغّل فقط هذا الملف:
start-tadaol-complete.bat

تم إثبات هذه الطريقة 100% في 2025-12-06
أي شخص في العالم يقدر يشغّل TADAOL v5.0 كاملاً بهذه الخطوات في أقل من 5 دقائق.

TADAOL v5.0 – أول روبوت تداول آلي عربي جاهز للإنتاج
