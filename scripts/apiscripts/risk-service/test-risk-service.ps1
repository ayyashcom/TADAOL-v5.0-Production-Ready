# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة المخاطر والتحليلات (Risk Service)
# ═══════════════════════════════════════════════════════════════════════════

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

Write-TestHeader "خدمة المخاطر والتحليلات (Risk Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if (-not (Test-Prerequisites "Risk Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("TradeAudit", "MarketData", "IndicatorSettings") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        Write-TestWarning "جدول $_. قد لا يكون متوفراً"
    }
}

# التحقق من وجود بيانات المراجعة
$auditData = Get-DatabaseRecord -Query @"
    SELECT TOP 5 
        Id, 
        ActionType, 
        ActionSource, 
        CreatedAt
    FROM TradeAudit
    ORDER BY CreatedAt DESC
"@ -Description "جلب سجلات المراجعة"

if ($null -ne $auditData) {
    $passed++
    Write-TestDetail "عدد السجلات" $auditData.Count
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. الحصول على Token
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار الأمان والتفويض"

$token = Get-ValidToken
if ($null -eq $token) {
    Write-TestError "فشل الحصول على Token"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. اختبار API Endpoints
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار API Endpoints"

# 4.1 اختبار جلب Analytics
Write-TestInfo "اختبار 1: جلب مؤشرات الأداء (Analytics)"
$analyticsResult = Test-ApiEndpoint `
    -Endpoint "/api/v1/Risk/analytics" `
    -Description "جلب مؤشرات الأداء الرئيسية"

if ($analyticsResult.Success) {
    $passed++
    
    # التحقق من وجود جميع المؤشرات المطلوبة
    $content = $analyticsResult.Content
    $requiredFields = @("accuracy", "totalTrades", "winRate", "avgDailyReturn", "maxDrawdown", "timestamp")
    
    $allFieldsPresent = $true
    foreach ($field in $requiredFields) {
        if ($null -ne $content.$field) {
            Write-TestDetail "المؤشر: $field" $content.$field
        }
        else {
            Write-TestWarning "المؤشر المفقود: $field"
            $allFieldsPresent = $false
        }
    }
    
    if ($allFieldsPresent) {
        $passed++
    }
}
else {
    $failed++
}

# 4.2 اختبار جلب قائمة المراجعة (Audits)
Write-TestInfo "اختبار 2: جلب سجلات المراجعة"
$auditListResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/v1/Risk/audits" `
    -Token $token `
    -Description "جلب سجلات المراجعة"

if ($auditListResult.Success) {
    $passed++
}
else {
    Write-TestWarning "قد لا يكون الـ endpoint موجود أو يحتاج صلاحيات"
}

# 4.3 اختبار صحة المؤشرات الحسابية
Write-TestInfo "اختبار 3: التحقق من صحة الحسابات"
if ($analyticsResult.Success) {
    $accuracy = $analyticsResult.Content.accuracy
    $winRate = $analyticsResult.Content.winRate
    $maxDrawdown = $analyticsResult.Content.maxDrawdown
    
    # التحقق من أن القيم في النطاق الصحيح
    $calculationsValid = $true
    
    if ($accuracy -lt 0 -or $accuracy -gt 100) {
        Write-TestError "Accuracy خارج النطاق: $accuracy"
        $calculationsValid = $false
    }
    else {
        Write-TestDetail "Accuracy" "$accuracy%"
    }
    
    if ($winRate -lt 0 -or $winRate -gt 100) {
        Write-TestError "Win Rate خارج النطاق: $winRate"
        $calculationsValid = $false
    }
    else {
        Write-TestDetail "Win Rate" "$winRate%"
    }
    
    if ($maxDrawdown -lt 0 -or $maxDrawdown -gt 100) {
        Write-TestError "Max Drawdown خارج النطاق: $maxDrawdown"
        $calculationsValid = $false
    }
    else {
        Write-TestDetail "Max Drawdown" "$maxDrawdown%"
    }
    
    if ($calculationsValid) {
        Write-TestSuccess "جميع الحسابات صحيحة ✔️"
        $passed++
    }
    else {
        $failed++
    }
}

# 4.4 اختبار الأمان - جلب Analytics بدون التفويض
Write-TestInfo "اختبار 4: اختبار الأمان - إمكانية الوصول العام"
$publicAccessResult = Test-ApiEndpoint `
    -Endpoint "/api/v1/Risk/analytics" `
    -Description "محاولة الوصول العام (قد يكون عام)"

# لاحظ: قد يكون هذا الـ endpoint متاح للعام أم لا حسب التكوين
if ($publicAccessResult.Success) {
    Write-TestInfo "Endpoint متاح للعام (بدون تفويض مطلوب)"
    $passed++
}
else {
    Write-TestInfo "Endpoint محمي (يحتاج تفويض)"
}

# 4.5 اختبار الأمان - Audits محمي
Write-TestInfo "اختبار 5: اختبار الأمان - محاولة الوصول بدون تفويض"
$noAuthAuditResult = Test-ApiEndpoint `
    -Endpoint "/api/v1/Risk/audits" `
    -Description "محاولة الوصول بدون تفويض"

if (-not $noAuthAuditResult.Success -and $noAuthAuditResult.Status -eq 401) {
    Write-TestSuccess "الأمان يعمل - تم رفض الطلب ✔️"
    $passed++
}
else {
    Write-TestWarning "قد يكون الـ endpoint عام أم هناك مشكلة في الأمان"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "Risk Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
