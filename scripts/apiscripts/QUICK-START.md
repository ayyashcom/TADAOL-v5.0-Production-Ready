# 🚀 دليل البدء السريع - نظام اختبار TADAOL API

## ✨ الميزات الرئيسية

- ✅ **اختبارات شاملة** لـ 6 خدمات رئيسية
- ✅ **أمان مضمون** - فحوصات تفويض قاسية
- ✅ **تسلسل ذكي** - اختبارات منظمة ومتعاقدة
- ✅ **بيانات حقيقية** - من قاعدة البيانات الفعلية
- ✅ **تقارير مفصلة** - نتائج واضحة وسهلة الفهم

---

## 📋 المتطلبات الأساسية

قبل البدء، تأكد من توفر:

1. **SQL Server** يعمل بشكل صحيح
2. **قاعدة البيانات** `TadaolDb` موجودة
3. **التطبيق** `Tadaol.API` يعمل على المنفذ 7002
4. **البيانات الأساسية**:
   - Tenant: موجود
   - User: testadmin@tadaol.com
   - Account: بها رصيد واضح
5. **PowerShell** إصدار 5.1 أو أحدث

---

## 🎯 خطوات البدء

### الخطوة 1: تشغيل التطبيق (إذا لم يكن يعمل)

```powershell
cd C:\TADAOL-Conversion
dotnet run --project src/Tadaol.API/Tadaol.API.csproj
```

**النتيجة المتوقعة:**
```
Now listening on: http://127.0.0.1:7002
Application started
```

### الخطوة 2: التحقق من قاعدة البيانات

```powershell
# تشغيل SQL Server Management Studio
# أو:
sqlcmd -S localhost -d TadaolDb -Q "SELECT @@VERSION"
```

### الخطوة 3: تشغيل الاختبارات

```powershell
# فتح PowerShell كمسؤول
cd C:\TADAOL-Conversion\scripts\apiscripts

# تشغيل جميع الاختبارات
.\run-all-tests.ps1
```

---

## 📊 النتائج المتوقعة

عند النجاح، ستشاهد:

```
╔════════════════════════════════════════════════════════════════╗
║   📊 التقرير النهائي الشامل                                   ║
╠════════════════════════════════════════════════════════════════╣
║ ✅ Auth Service : نجح                                         ║
║ ✅ Account Service : نجح                                      ║
║ ✅ Trading Service : نجح                                      ║
║ ✅ Risk Service : نجح                                         ║
║ ✅ Admin Service : نجح                                        ║
║ ✅ AI Service : نجح                                           ║
╠════════════════════════════════════════════════════════════════╣
║ ✅ نجح: 6                                                      ║
║ ❌ فشل: 0                                                      ║
║ ⏱️ الوقت الإجمالي: 45.23 ثانية                                ║
╚════════════════════════════════════════════════════════════════╝

🎉 جميع الخدمات تمت اختبارها بنجاح!
✅ النظام جاهز للإنتاج
```

---

## 🔍 اختبار خدمة واحدة

إذا أردت اختبار خدمة واحدة فقط:

```powershell
cd C:\TADAOL-Conversion\scripts\apiscripts

# خدمة المصادقة
.\auth-service\test-auth-service.ps1

# خدمة الحسابات
.\account-service\test-account-service.ps1

# خدمة التداول
.\trading-service\test-trading-service.ps1

# خدمة المخاطر
.\risk-service\test-risk-service.ps1

# خدمة الإدارة
.\admin-service\test-admin-service.ps1

# خدمة الذكاء الاصطناعي
.\ai-service\test-ai-service.ps1
```

---

## 🐛 استكشاف المشاكل

### المشكلة: "فشل الاتصال بقاعدة البيانات"

```powershell
# 1. التحقق من أن SQL Server يعمل
Get-Service "MSSQLSERVER" | Start-Service

# 2. التحقق من الاتصال
sqlcmd -S localhost -d TadaolDb -Q "SELECT COUNT(*) FROM Users"
```

### المشكلة: "API لم يتم الوصول إليه"

```powershell
# 1. تشغيل التطبيق
dotnet run --project src/Tadaol.API/Tadaol.API.csproj

# 2. التحقق من الاتصال
Invoke-WebRequest -Uri "http://127.0.0.1:7002/health/live"
```

### المشكلة: "فشل تسجيل الدخول"

```powershell
# 1. التحقق من وجود المستخدم
sqlcmd -S localhost -d TadaolDb -Q "SELECT * FROM Users WHERE Email = 'testadmin@tadaol.com'"

# 2. إعادة تعيين كلمة المرور (إذا لزم الأمر)
sqlcmd -S localhost -d TadaolDb -Q @"
UPDATE Users 
SET PasswordHash = 'newHash' 
WHERE Email = 'testadmin@tadaol.com'
"@
```

---

## 📈 شرح الاختبارات

### 🔐 الأمان (Security Tests)

كل خدمة تختبر:
- ✅ الوصول **مع** Token صحيح (200 OK)
- ✅ الوصول **بدون** Token (401 Unauthorized)
- ✅ الوصول مع Token **خاطئ** (401 Unauthorized)
- ✅ الوصول مع **صلاحيات ناقصة** (403 Forbidden)

### 📊 قاعدة البيانات (Database Tests)

كل خدمة تختبر:
- ✅ وجود **الجداول** الضرورية
- ✅ وجود **البيانات** المطلوبة
- ✅ صحة **قيم البيانات**
- ✅ التحقق من **الحقول الحرجة**

### 🔄 التسلسل (Sequential Tests)

الاختبارات تعمل بترتيب:
```
1. المصادقة ← الحصول على Token
   ↓
2. الحسابات ← استخدام Token
   ↓
3. التداول ← اختبار العمليات
   ↓
4. المخاطر ← التحقق من التحليلات
   ↓
5. الإدارة ← عمليات إدارية
   ↓
6. الذكاء الاصطناعي ← اختبارات متقدمة
```

---

## 💡 نصائح مهمة

### ✨ أفضل الممارسات

1. **شغّل التطبيق أولاً**
   ```powershell
   # في terminal منفصل
   cd C:\TADAOL-Conversion
   dotnet run --project src/Tadaol.API/Tadaol.API.csproj
   ```

2. **استخدم PowerShell كمسؤول**
   ```powershell
   # انقر بزر الماوس الأيمن → Run as Administrator
   ```

3. **تحقق من قاعدة البيانات قبل البدء**
   ```powershell
   # من قائمة البدء → SQL Server Management Studio
   # تأكد من وجود قاعدة البيانات "TadaolDb"
   ```

### ⚠️ ملاحظات هامة

- ❌ لا تشغّل اختبارات متعددة في نفس الوقت
- ❌ لا تعدّل بيانات المستخدم أثناء الاختبارات
- ✅ انتظر انتهاء سكريبت قبل تشغيل آخر
- ✅ احفظ نتائج الاختبارات للمراجعة

---

## 📞 معلومات إضافية

### الملفات المهمة

```
scripts/apiscripts/
├── README.md                          # التوثيق الكامل
├── run-all-tests.ps1                 # السكريبت الرئيسي
├── common/
│   └── shared-functions.ps1          # الدوال المشتركة
└── [service]/
    └── test-[service]-service.ps1    # اختبار الخدمة
```

### الأوامر المفيدة

```powershell
# تشغيل الاختبارات مع تجاوز الفشل
.\run-all-tests.ps1 -SkipFailures

# تشغيل خدمة واحدة فقط
.\auth-service\test-auth-service.ps1

# عرض نتائج التطبيق
dotnet build --configuration Release
```

---

## ✅ قائمة التحقق قبل الاختبار

- [ ] SQL Server يعمل
- [ ] قاعدة البيانات TadaolDb موجودة
- [ ] التطبيق يعمل على http://127.0.0.1:7002
- [ ] المستخدم testadmin@tadaol.com موجود
- [ ] الحساب 1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7 موجود
- [ ] PowerShell مفتوح كمسؤول
- [ ] لا توجد نوافذ أخرى تشغل أوامر SQL

---

**🎯 جاهز للبدء! اختبر الآن وتأكد من سلامة نظامك**

**التاريخ**: 2025-12-01  
**الإصدار**: 1.0  
**الحالة**: ✅ جاهز للاستخدام
