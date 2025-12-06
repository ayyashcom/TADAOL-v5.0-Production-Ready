# المرجع السريع للقواعد - TADAOL v5.0

## 🚨 القواعد الأساسية الحمراء

### ❌ ممنوع تماماً
- تغيير الهيكلية أو إنشاء ملفات دون إذن
- تعديل دون توثيق واضح  
- حذف السجلات
- تجاهل الجلسات غير المكتملة
- إنشاء ملفات مكررة أو دوال ذات وظيفة مشابهة
- حفظ تقارير/سكربتات في مكان خاطئ
- تقديم معلومات غير مؤكدة أو غير مدعومة

### ✅ إلزامي دائماً
- جميع الردود باللغة العربية فقط
- قراءة `progress.txt` قبل البدء
- تسجيل العمليات في `progress.txt` قبل التنفيذ
- الصدق المطلق والشفافية الكاملة
- تقديم البرهان مع كل إدعاء
- فحص فوري بعد كل إجراء
- مراجعة الملفات المرجعية قبل العمل

---

## 📁 تنظيم الملفات (إلزامي)

```
progress.txt                    # سجل الجلسات (إضافة فقط)
reports/report-name-yyyy-mm-dd.md  # التقارير
scripts/                        # السكربتات
docs/                          # التوثيق
test/                          # الاختبارات
evidence/session-yyyy-mm-dd/    # الأدلة والبراهين
```

---

## 🔗 قاعدة البيانات (SSOT)

**Connection String النهائي:**
```
Server=localhost\\SQLEXPRESS;Database=tadaol_db;Trusted_Connection=true;TrustServerCertificate=true;MultipleActiveResultSets=true
```

**النظام:** **Microsoft SQL Server (LocalDB/SQL Express) - قاعدة البيانات الأساسية والوحيدة**  
**EF Core:** Microsoft.EntityFrameworkCore.SqlServer 8.0.0  
**ملاحظة:** جميع العمليات يجب أن تتعامل مع SQL Server بشكل أساسي، يمنع استخدام أي قاعدة بيانات أخرى

---

## 📊 KPIs الرئيسية

### الأداء
- API Response: <100ms
- Database Queries: <50ms  
- Memory: <500MB/service
- Test Coverage: >90%

### الأعمال
- Annual Return: >15%
- Signal Accuracy: >85%
- Max Drawdown: <20%
- User Satisfaction: >4.5/5

### التطوير
- Task Success Rate: ≥95%
- Build Time: <5 minutes
- Rollback Rate: ≤5%
- Execution Time: ≤60 seconds

---

## 🔄 دورة حياة الجلسة

1. **تحقق أولي**: `progress.txt`, `vision.md`, `agent.md`
2. **سجل المهمة**: `progress.txt` قبل التنفيذ
3. **نفذ**: مع توثيق واختبارات
4. **تحقق**: فحص بعد الإجراء
5. **وثّق**: `CHANGELOG.md`, session-end
6. **راجع**: تقرير للمستخدم

---

## 🏗️ الهيكلية التقنية

- **Backend**: C# .NET 9.0 + EF Core SQL Server
- **Frontend**: React 18+ + TypeScript  
- **Architecture**: Clean Architecture + CQRS + DDD + SOLID
- **Layers**: Market Analysts → Portfolio Manager → Broker

---

## 📞 نماذج التواصل

### طلب توضيح
> "وضّح المطلوب: تعديل Handler أم Redux slice؟"

### إتمام مهمة  
> "تم تنفيذ [ID]. التفاصيل في progress.txt - Tests 100%, Latency <100ms"

### اكتشاف تعارض
> "اكتُشف duplication. Reuse base class أم refactor؟"

---

## 🛡️ الأمان والامتثال

- **Authentication**: JWT + refresh tokens
- **Authorization**: Role-based access control
- **Encryption**: TLS 1.3
- **GDPR**: Data minimization, right to erasure, audit trails
- **Input Validation**: FluentValidation

---

## ⚡ إجراءات الطوارئ

### عند الفشل
1. سجل في `autofix.log` مع التوقيت
2. أعد المحاولة (max 50 مرة)
3. رفع لـ `Supervisor Agent` بعد استنفاد المحاولات
4. وثق في `progress.txt`

### التجاوزات
1. سجل السبب في `progress.txt`
2. احصل على موافقة `Supervisor Agent`
3. ضمّن الاستثناء بتقرير الجلسة

---

## 📋 قائمة فحص سريعة

قبل البدء:
- [ ] قراءة `progress.txt`
- [ ] مراجعة الملفات المرجعية
- [ ] التحقق من اتصال SQL Server

بعد التنفيذ:
- [ ] تشغيل الاختبارات
- [ ] التحقق من التكامل
- [ ] تسجيل النتيجة في `progress.txt`
- [ ] تحديث `CHANGELOG.md`

---

*المرجع الكامل: `docs/TADAOL-COMPLETE-RULES-v5.0-AR.md`*  
*آخر تحديث: 29 نوفمبر 2025*
