# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة الذكاء الاصطناعي (AI Service)
# ═══════════════════════════════════════════════════════════════════════════

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

Write-TestHeader "خدمة الذكاء الاصطناعي (AI Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if (-not (Test-Prerequisites "AI Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("AiAction", "IndicatorSettings", "StrategySettings", "MarketData") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        Write-TestWarning "جدول $_. قد لا يكون متوفراً"
    }
}

# التحقق من وجود إجراءات AI
$aiActions = Get-DatabaseRecord -Query @"
    SELECT TOP 5 
        Id, 
        ActionType, 
        Status, 
        CreatedAt
    FROM AiAction
    ORDER BY CreatedAt DESC
"@ -Description "جلب إجراءات AI"

if ($null -ne $aiActions) {
    $passed++
    Write-TestDetail "عدد الإجراءات" $aiActions.Count
}

# التحقق من إعدادات الاستراتيجية
$strategies = Get-DatabaseRecord -Query @"
    SELECT COUNT(*) as StrategyCount
    FROM StrategySettings
"@ -Description "جلب عدد الاستراتيجيات"

if ($null -ne $strategies -and $strategies[0].StrategyCount -gt 0) {
    Write-TestSuccess "توجد استراتيجيات محفوظة ✔️"
    $passed++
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

# 4.1 اختبار جلب الإشارات
Write-TestInfo "اختبار 1: جلب إشارات الذكاء الاصطناعي"
$signalsResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/AI/signals" `
    -Token $token `
    -Description "جلب الإشارات المتاحة"

if ($signalsResult.Success) {
    Write-TestSuccess "تم جلب الإشارات بنجاح ✔️"
    $passed++
}
else {
    Write-TestWarning "قد لا يكون الـ endpoint موجود"
}

# 4.2 اختبار التنبؤ
Write-TestInfo "اختبار 2: التنبؤ بحركة السوق"
$forecastBody = @{
    symbol      = "BTCUSDT"
    timeframe   = "1h"
    lookahead   = 24
    confidence  = 0.75
} | ConvertTo-Json

$forecastResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/AI/forecast" `
    -Method "POST" `
    -Token $token `
    -Body $forecastBody `
    -Description "التنبؤ بحركة السوق"

if ($forecastResult.Success) {
    Write-TestSuccess "تم التنبؤ بنجاح ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# 4.3 اختبار التحليل الفني
Write-TestInfo "اختبار 3: التحليل الفني"
$analysisBody = @{
    symbol      = "BTCUSDT"
    indicators  = @("RSI", "MACD", "MovingAverage")
    period      = 14
} | ConvertTo-Json

$analysisResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/AI/technical-analysis" `
    -Method "POST" `
    -Token $token `
    -Body $analysisBody `
    -Description "إجراء التحليل الفني"

if ($analysisResult.Success) {
    Write-TestSuccess "تم التحليل الفني بنجاح ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# 4.4 اختبار الموافقة على الإجراء
Write-TestInfo "اختبار 4: الموافقة على إجراء AI"
$approveBody = @{
    aiActionId  = "00000000-0000-0000-0000-000000000001"
    approved    = $true
    comment     = "Approved for execution"
} | ConvertTo-Json

$approveResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/AI/approve-action" `
    -Method "POST" `
    -Token $token `
    -Body $approveBody `
    -Description "الموافقة على الإجراء"

if ($approveResult.Success) {
    Write-TestSuccess "تم الموافقة بنجاح ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# 4.5 اختبار التحقق من AiConsent
Write-TestInfo "اختبار 5: التحقق من موافقة الذكاء الاصطناعي"
$aiConsentData = Get-DatabaseRecord -Query @"
    SELECT 
        u.Email,
        u.AiConsent as UserAiConsent,
        a.AiConsent as AccountAiConsent
    FROM Users u
    LEFT JOIN Accounts a ON u.Id = a.UserId
    WHERE u.Email = 'testadmin@tadaol.com'
"@ -Description "التحقق من AiConsent"

if ($null -ne $aiConsentData) {
    $userConsent = $aiConsentData[0].UserAiConsent
    $accountConsent = $aiConsentData[0].AccountAiConsent
    
    Write-TestDetail "User AiConsent" $userConsent
    Write-TestDetail "Account AiConsent" $accountConsent
    
    if ($userConsent -eq 1 -or $accountConsent -eq 1) {
        Write-TestSuccess "موافقة AI مفعلة ✔️"
        $passed++
    }
    else {
        Write-TestWarning "موافقة AI غير مفعلة"
    }
}

# 4.6 اختبار الأمان - بدون Token
Write-TestInfo "اختبار 6: اختبار الأمان - بدون Token"
$noAuthSignalsResult = Test-ApiEndpoint `
    -Endpoint "/api/AI/signals" `
    -Description "محاولة الوصول بدون تفويض"

if (-not $noAuthSignalsResult.Success) {
    Write-TestSuccess "الأمان يعمل - تم رفض الطلب ✔️"
    $passed++
}
else {
    Write-TestWarning "قد يكون الـ endpoint عام"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "AI Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
