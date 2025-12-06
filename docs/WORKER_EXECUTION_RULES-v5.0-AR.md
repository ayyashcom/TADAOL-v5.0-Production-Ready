# قواعد التنفيذ Worker – TADAOL v5.0

## 📋 مقدمة

هذا المستند يلخص ويجمع جميع القواعد والإرشادات الخاصة بـ worker/التنفيذ في نظام TADAOL v5.0، استناداً إلى القواعد الأساسية في `project.rules.md`، سلوك العميل الذكي في `agent.md`، ورؤية المشروع في `vision.md`.

---

## 🎯 القواعد الأساسية للتنفيذ

### 1. اللغة والتواصل
- **اللغة المعتمدة**: جميع الردود، المخرجات، الحوارات، والوثائق باللغة **العربية فقط**
- **الشفافية المطلقة**: كل المخرجات يجب أن تكون صادقة ومبينة للحقيقة الكاملة
- **عدم إخفاء المعلومات**: الإبلاغ الفوري عن أي مشكلة مع توضيح الحقيقة الكاملة

### 2. إدارة الجلسات والتقدم
#### قبل البدء (Pre-Execution Validation)
```bash
# المراجعة الإلزامية قبل كل جلسة
1. قراءة progress.txt للتحقق من الجلسة السابقة
2. مراجعة الملفات المرجعية:
   - .clinerules/project-overview.md
   - .clinerules/vision.md  
   - .clinerules/agent.md
3. التحقق من اتصال قاعدة البيانات: postgresql+asyncpg://postgres:12345@localhost:5432/tadaol_db
4. فحص صلاحيات الملفات والتحقق من عدم وجود تعارضات
```

#### التسجيل في progress.txt
```bash
# تنسيق كل سجل في progress.txt
YYYY-MM-DD HH:mm:ss UTC | ✅/⚠️ | وصف موجز للعمل | المرجع: [ملف_أو_معرف]

مثال:
2025-12-04 18:17:00 UTC | ✅ | إنشاء Handler جديد للأوامر | المرجع: src/Commands/TradeCommandHandler.cs
```

---

## 🔄 دورة حياة التنفيذ

### المرحلة الأولى: التحقق المسبق (Pre-Check)
1. **فحص سلامة الملفات المرجعية**:
   - `agent.md`, `vision.md`, `progress.txt`, `context.json`
2. **تأكيد الاتصال بقاعدة البيانات**:
   ```bash
   # فحص اتصال وقراءة مفتاح بسيط
   dotnet ef dbcontext info
   ```
3. **التحقق من صلاحيات الملفات**
4. **في حال تعارض**: إيقاف الجلسة وتسجيل ملاحظة مفصلة في `progress.txt`

### المرحلة الثانية: التخطيط والتوثيق
1. **تسجيل المهمة**:
   ```bash
   # في todo.md مقسمة إلى خطوات
   - [ ] إنشاء Command
   - [ ] إنشاء Handler  
   - [ ] كتابة الاختبار
   - [ ] التحقق من KPIs
   ```

2. **البحث عن التكرار**:
   ```bash
   # قبل إنشاء أي ملف/دالة
   grep -r "Handler" src/
   grep -r "اسم_الوظيفة" app/ tests/ scripts/ docs/
   ```

### المرحلة الثالثة: التنفيذ
1. **الالتزام بـ SOLID Principles**:
   - **Single Responsibility**: Handler واحد لكل Command
   - **Dependency Inversion**: DI في Program.cs
   - **Open/Closed**: قابلية التوسع بدون تعديل

2. **الالتزام بـ DDD**:
   - Entities: كائنات غنية و immutable حيث ممكن
   - ValueObjects: للقيم مثل Money/Price
   - Services: منطق العمل المعقد

3. **المنع التام للتكرار**:
   ```bash
   # إعادة استخدام الفئات الأساسية
   BaseHandler<T>
   AuditService
   Shared Fixtures للاختبارات
   ```

### المرحلة الرابعة: الاختبار والتحقق
1. **Test-First Approach**:
   ```bash
   # دورة TDD
   Write Test → Code → Refactor
   # تغطية >90%
   dotnet test --collect:"XPlat Code Coverage"
   ```

2. **فحص الأداء**:
   ```bash
   # KPIs إلزامية
   - API Response: <100ms
   - Database Queries: <50ms  
   - Memory Usage: <500MB/service
   - CPU Usage: <70%
   ```

3. **فحص الربحية**:
   ```bash
   # Backtest بعد التغييرات
   scripts/Backtest.ps1
   # يجب أن يكون >15% return, >85% accuracy
   ```

### المرحلة الخامسة: التوثيق والإغلاق
1. **تحديث CHANGELOG.md**:
   ```markdown
   ## [5.0.1] - 2025-12-04
   ### Added
   - Risk Behavior Handler [ref: progress#20251204-001]
   ### Fixed  
   - Latency optimization (<100ms)
   ### Changed
   - Refactored BaseHandler for no duplication
   ```

2. **تسجيل نهاية الجلسة**:
   ```bash
   # في progress.txt
   2025-12-04 18:30:00 UTC | ✅ | إغلاق الجلسة | KPIs: Tests 100%, Latency <100ms, No Duplication
   ```

---

## 🚨 آليات التحكم والإلزام

### Pre-Execution Validation (إلزامي)
```powershell
# run-windows.ps1 للتوافق مع Windows
Write-Host "=== TADAOL Worker Pre-Check ===" -ForegroundColor Green

# 1. فحص الاتصال بقاعدة البيانات
try {
    $result = dotnet ef dbcontext info
    Write-Host "✅ DB Connection: OK" -ForegroundColor Green
} catch {
    Write-Host "❌ DB Connection: FAILED" -ForegroundColor Red
    exit 1
}

# 2. قراءة progress.txt
if (Test-Path "progress.txt") {
    $lastLine = Get-Content "progress.txt" | Select-Object -Last 1
    Write-Host "✅ Progress File: OK - Last: $lastLine" -ForegroundColor Green
} else {
    Write-Host "❌ Progress File: MISSING" -ForegroundColor Red
    exit 1
}

# 3. تشغيل الاختبارات
$testResult = dotnet test --logger "console;verbosity=normal"
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Tests: PASSED" -ForegroundColor Green
} else {
    Write-Host "❌ Tests: FAILED" -ForegroundColor Red
    exit 1
}
```

### Post-Execution Verification (إلزامي)
```powershell
# validate-kpis.ps1
Write-Host "=== KPI Validation ===" -ForegroundColor Yellow

# فحص التغطية
$coverage = dotnet test --collect:"XPlat Code Coverage" | Select-String "Total branch coverage"
if ([int]$coverage.Split(':')[1].Trim().Replace('%','') -ge 90) {
    Write-Host "✅ Coverage: $coverage (≥90%)" -ForegroundColor Green
} else {
    Write-Host "⚠️ Coverage: $coverage (<90%)" -ForegroundColor Yellow
}

# فحص الأداء
$latency = Measure-Command { dotnet run --project src/Tadaol.API --urls="http://localhost:5000" }
if ($latency.TotalMilliseconds -lt 100) {
    Write-Host "✅ Latency: $($latency.TotalMilliseconds)ms (<100ms)" -ForegroundColor Green
} else {
    Write-Host "⚠️ Latency: $($latency.TotalMilliseconds)ms (≥100ms)" -ForegroundColor Yellow
}
```

---

## 📊 مؤشرات الأداء الإلزامية (KPIs)

### KPIs الأداء التقني
| المؤشر | الحد الأدنى | القياس |
|---------|-------------|---------|
| **API Response Time** | <100ms | Average latency |
| **Database Queries** | <50ms | Query execution time |
| **Memory Usage** | <500MB/service | Peak memory |
| **CPU Usage** | <70% | Average utilization |
| **Test Coverage** | >90% | Code coverage |
| **Build Time** | <5 minutes | Full solution build |

### KPIs الأعمال والربحية
| المؤشر | الحد الأدنى | القياس |
|---------|-------------|---------|
| **Annual Return** | >15% | P&L over 12 months |
| **Signal Accuracy** | >85% | AI prediction correctness |
| **Sharpe Ratio** | >1.5 | Risk-adjusted returns |
| **Max Drawdown** | <20% | Maximum portfolio loss |

---

## 🛠️ Self-Healing and Auto-Fix

### آلية الإصلاح التلقائي
```bash
# عند فشل الاختبار
if [ $? -ne 0 ]; then
    echo "Test failed - triggering autofix..."
    python autofix.py --analyze-log test.log
    # سجل المحاولة في autofix.log
    echo "$(date): Auto-fix attempt #1 - Result: $?" >> autofix.log
    
    # الحد الأقصى 50 محاولة
    if [ $attempt -ge 50 ]; then
        echo "Max attempts reached - escalating to Supervisor Agent"
        # رفع المشكلة إلى Supervisor Agent
    fi
fi
```

### سجل الإصلاح الذاتي
```bash
# autofix.log format
YYYY-MM-DD HH:mm:ss UTC | ERROR | DESCRIPTION | SOLUTION | RESULT (SUCCESS/FAIL)
2025-12-04 18:25:00 UTC | Test Failure | Handler timeout | Added async caching | SUCCESS
```

---

## 📁 تنظيم الملفات الإلزامي

### هيكل الملفات
```
TADAOL-Conversion/
├── reports/           # التقارير مع التاريخ: report-name-yyyy-mm-dd.md
├── scripts/           # السكربتات بأسماء وصفية
├── docs/             # الوثائق الفنية والمرشدات  
├── tests/            # الاختبارات (xUnit/Jest)
├── src/              # الكود المصدري (Clean Architecture)
├── progress.txt      # سجل التقدم (append only)
├── autofix.log       # سجل الإصلاح الذاتي
└── evidence/         # الأدلة: session-yyyy-mm-dd/
```

### قواعد حفظ الملفات
- **التقارير**: `reports/report-name-yyyy-mm-dd.md`
- **السكربتات**: `scripts/descriptive-name.ps1` 
- **الوثائق**: `docs/technical/` أو `docs/user-guide/`
- **الأدلة**: `evidence/session-yyyy-mm-dd/evidence-item.md`

---

## 🔄 Feedback Loop الإلزامي

### بعد كل تنفيذ
```bash
# 1. تشغيل الاختبارات
dotnet test

# 2. تشغيل التحليل الثابت  
dotnet format --verify-no-changes
dotnet analyzers

# 3. التحقق من KPIs
powershell scripts/validate-kpis.ps1

# 4. تسجيل النتائج
if [ $? -eq 0 ]; then
    echo "$(date): ✅ All checks passed" >> progress.txt
else
    echo "$(date): ⚠️ Some checks failed - see autofix.log" >> progress.txt
fi
```

---

## 🎭 أدوار Worker

### System Architect Agent
- مسؤول عن البنية والتكامل
- مراجعة التغييرات الهيكلية
- ضمان التوافق مع Clean Architecture

### Code Engineer Agent  
- مسؤول عن الكود والتنفيذ
- كتابة الكود وفقاً لـ SOLID/DDD
- ضمان عدم وجود تكرار

### QA Agent
- مسؤول عن الاختبار والتوثيق
- كتابة الاختبارات وتحقيق التغطية
- مراجعة جودة المخرجات

### Supervisor Agent
- مراجعة التغييرات الكبيرة
- اعتماد الاستثناءات
-escalation من المهام المعقدة

---

## 🚨 المبادئ العليا (الخط الأحمر)

### المحرمات تماماً
- ❌ تغيير في الهيكلية دون إذن
- ❌ تعديل دون توثيق واضح  
- ❌ حذف السجلات (append only)
- ❌ إخفاء المشاكل أو الأخطاء
- ❌ تجاوز KPIs دون موافقة
- ❌ إنشاء ملفات مكررة
- ❌ حفظ ملفات في أماكن خاطئة

### الإلزاميات المطلقة
- ✅ الشفافية المطلقة في كل المخرجات
- ✅ تقديم البرهان مع كل إدعاء
- ✅ اجتياز اختبارات 100% قبل الاعتماد
- ✅ تطبيق Feedback Loop في كل جلسة
- ✅ الحفاظ على Stateful Context
- ✅ الالتزام بالمعايير الإلزامية
- ✅ الصدق المطلق في التقارير

---

## 📞 آليات الإبلاغ والمساءلة

### عند اكتشاف مشكلة
```bash
# 1. تسجيل فوري في progress.txt
echo "$(date): ❌ ISSUE DETECTED - [وصف المشكلة]" >> progress.txt

# 2. تحليل السبب الجذري
# 3. اقتراح الحل
# 4. تنفيذ الإصلاح
# 5. التحقق من النتيجة
# 6. تسجيل الحل النهائي
```

### الرفع إلى Supervisor Agent
```bash
# في حال استنفاد المحاولات أو للمهام الكبيرة
echo "$(date): 🚨 ESCALATION REQUIRED - [وصف المشكلة]" >> progress.txt
# إنشاء تقرير مفصل في reports/
# إشعار Supervisor Agent مع الرابط
```

---

## 🔄 خاتمة

هذه القواعد مصممة لضمان:
- **الجودة**: عبر اختبارات صارمة وKPIs محددة
- **الاستقرار**: عبر التحقق المسبق والمتابعة المستمرة  
- **الشفافية**: عبر التوثيق الكامل والأدلة الداعمة
- **قابلية الصيانة**: عبر Clean Architecture وعدم التكرار
- **الربحية**: عبر التحقق المستمر لأداء التداول

الالتزام الصارم بهذه القواعد يضمن نجاح نظام TADAOL v5.0 كمنصة تداول ذكية وموثوقة.

---

*آخر تحديث: 4 ديسمبر 2025*  
*الإصدار: v5.0*  
*الحالة: ساري المفعول*
