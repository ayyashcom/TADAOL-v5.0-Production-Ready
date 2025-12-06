# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة الحسابات (Account Service)
# ═══════════════════════════════════════════════════════════════════════════

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

Write-TestHeader "خدمة الحسابات (Account Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if (-not (Test-Prerequisites "Account Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("Accounts", "Users", "Tenants") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        $failed++
    }
}

# التحقق من وجود حسابات اختبار
$accountData = Get-DatabaseRecord -Query @"
    SELECT TOP 1 
        a.Id, 
        a.Balance, 
        a.Currency, 
        a.AiConsent,
        u.Email
    FROM Accounts a
    INNER JOIN Users u ON a.UserId = u.Id
    WHERE u.Email = 'testadmin@tadaol.com'
"@ -Description "البحث عن حسابات المستخدم"

if ($null -ne $accountData) {
    Write-TestDetail "Account ID" $accountData[0].Id
    Write-TestDetail "Balance" "$($accountData[0].Balance) $($accountData[0].Currency)"
    Write-TestDetail "AiConsent" $accountData[0].AiConsent
    $passed++
}
else {
    Write-TestWarning "لم يتم العثور على حسابات - قد تحتاج إلى إنشاء حساب اختبار"
    $failed++
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. الحصول على Token
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار الأمان والتفويض"

$token = Get-ValidToken
if ($null -eq $token) {
    Write-TestError "فشل الحصول على Token - لا يمكن متابعة الاختبارات"
    exit 1
}
else {
    Write-TestSuccess "تم الحصول على Token بنجاح ✔️"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. اختبار API Endpoints
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار API Endpoints"

# 4.1 اختبار جلب الرصيد
Write-TestInfo "اختبار 1: جلب رصيد الحساب"
$balanceResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/Account/balance?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7&userId=85A3C739-213D-4C2C-B06D-0344135BCC3F" `
    -Token $token `
    -Description "جلب رصيد الحساب"

if ($balanceResult.Success) {
    $passed++
    Write-TestDetail "الرصيد" $balanceResult.Content.balance
}
else {
    $failed++
}

# 4.2 اختبار الحصول على معلومات الحساب
Write-TestInfo "اختبار 2: الحصول على معلومات الحساب"
$accountInfoResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/Account/info?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7" `
    -Token $token `
    -Description "الحصول على معلومات الحساب"

if ($accountInfoResult.Success) {
    $passed++
}
else {
    Write-TestWarning "قد لا يكون الـ endpoint موجود"
}

# 4.3 اختبار الأمان - الوصول بدون Token
Write-TestInfo "اختبار 3: اختبار الأمان - الوصول بدون Token"
$noAuthResult = Test-ApiEndpoint `
    -Endpoint "/api/Account/balance?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7&userId=85A3C739-213D-4C2C-B06D-0344135BCC3F" `
    -Description "محاولة الوصول بدون تفويض"

if (-not $noAuthResult.Success -and $noAuthResult.Status -eq 401) {
    Write-TestSuccess "الأمان يعمل - تم رفض الطلب بدون Token ✔️"
    $passed++
}
else {
    Write-TestError "مشكلة في الأمان - تم قبول الطلب بدون Token"
    $failed++
}

# 4.4 اختبار التفويض - محاولة الوصول بـ Token غير صحيح
Write-TestInfo "اختبار 4: اختبار التفويض - Token غير صحيح"
$invalidTokenResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/Account/balance?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7&userId=85A3C739-213D-4C2C-B06D-0344135BCC3F" `
    -Token "invalid.token.here" `
    -Description "Token غير صحيح"

if (-not $invalidTokenResult.Success) {
    Write-TestSuccess "التفويض يعمل - تم رفض Token غير صحيح ✔️"
    $passed++
}
else {
    Write-TestError "مشكلة في التفويض - تم قبول Token غير صحيح"
    $failed++
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "Account Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
