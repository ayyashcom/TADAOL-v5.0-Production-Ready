# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة المصادقة (Auth Service)
# ═══════════════════════════════════════════════════════════════════════════

# استيراد الدوال المشتركة
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "خدمة المصادقة (Auth Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# التحقق من الشروط المسبقة
if (-not (Test-Prerequisites "Auth Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("Users", "Tenants", "Accounts") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        $failed++
    }
}

# التحقق من وجود مستخدم اختبار
$userData = Get-DatabaseRecord -Query "SELECT TOP 1 Id, Email, AiConsent FROM Users WHERE Email = 'testadmin@tadaol.com'" -Description "البحث عن مستخدم الاختبار"
if ($null -ne $userData) {
    Write-TestDetail "User ID" $userData[0].Id
    Write-TestDetail "Email" $userData[0].Email
    Write-TestDetail "AiConsent" $userData[0].AiConsent
    $passed++
}
else {
    Write-TestWarning "لم يتم العثور على مستخدم الاختبار - قد تحتاج إلى إنشاء واحد"
    $failed++
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. اختبار API Endpoints
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار API Endpoints"

# 3.1 اختبار Login
Write-TestInfo "اختبار 1: تسجيل الدخول (Login)"
$loginBody = @{
    email    = "testadmin@tadaol.com"
    password = "Test@1234"
} | ConvertTo-Json

$loginResult = Test-ApiEndpoint -Endpoint "/api/auth/login" -Method "POST" -Body $loginBody -Description "تسجيل الدخول"

if ($loginResult.Success) {
    $token = $loginResult.Content.token
    Write-TestDetail "Token" ($token.Substring(0, 20) + "...")
    $passed++
}
else {
    Write-TestWarning "فشل تسجيل الدخول - قد تكون بيانات الاعتماد غير صحيحة"
    $failed++
}

# 3.2 اختبار Health Check (بدون تفويض)
Write-TestInfo "اختبار 2: فحص صحة النظام (Health Check)"
$healthResult = Test-ApiEndpoint -Endpoint "/health/live" -Description "فحص صحة النظام"
if ($healthResult.Success) {
    $passed++
}
else {
    $failed++
}

# 3.3 اختبار جلب بيانات محمية (إذا كان لديك token)
if ($loginResult.Success) {
    Write-TestInfo "اختبار 3: جلب بيانات محمية بـ Token"
    
    $protectedResult = Test-ApiEndpointWithAuth `
        -Endpoint "/api/account/balance?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7&userId=85A3C739-213D-4C2C-B06D-0344135BCC3F" `
        -Token $token `
        -Description "جلب رصيد الحساب"
    
    if ($protectedResult.Success) {
        $passed++
    }
    else {
        Write-TestWarning "فشل جلب بيانات الحساب - تحقق من وجود الحساب في قاعدة البيانات"
        $failed++
    }
    
    # 3.4 اختبار أمان: محاولة الوصول بدون Token
    Write-TestInfo "اختبار 4: اختبار الأمان - محاولة الوصول بدون Token"
    $noTokenResult = Test-ApiEndpoint -Endpoint "/api/account/balance?accountId=1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7&userId=85A3C739-213D-4C2C-B06D-0344135BCC3F" -Description "محاولة بدون Token"
    
    if (-not $noTokenResult.Success -and $noTokenResult.Status -eq 401) {
        Write-TestSuccess "الأمان يعمل بشكل صحيح - تم رفض الطلب بدون Token ✔️"
        $passed++
    }
    else {
        Write-TestError "مشكلة في الأمان - تم قبول الطلب بدون Token"
        $failed++
    }
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "Auth Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
