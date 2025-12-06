# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة التداول (Trading Service)
# ═══════════════════════════════════════════════════════════════════════════

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

Write-TestHeader "خدمة التداول (Trading Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if (-not (Test-Prerequisites "Trading Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("Orders", "Trades", "Accounts", "Positions") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        Write-TestWarning "جدول $_. قد لا يكون متوفراً"
        $failed++
    }
}

# التحقق من وجود أوامر
$ordersData = Get-DatabaseRecord -Query @"
    SELECT TOP 5 
        Id, 
        Symbol, 
        OrderStatus, 
        CreatedAt
    FROM Orders
    WHERE AccountId = '1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7'
    ORDER BY CreatedAt DESC
"@ -Description "جلب الأوامر الأخيرة"

if ($null -ne $ordersData) {
    $passed++
    Write-TestDetail "عدد الأوامر" $ordersData.Count
}
else {
    Write-TestWarning "لم يتم العثور على أوامر"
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

# 4.1 اختبار إنشاء أمر (Create Order)
Write-TestInfo "اختبار 1: إنشاء أمر تداول"
$orderBody = @{
    accountId = "1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7"
    symbol    = "BTCUSDT"
    side      = "BUY"
    quantity  = 0.001
    price     = 45000
    orderType = "LIMIT"
} | ConvertTo-Json

$createOrderResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/Trading/create-order" `
    -Method "POST" `
    -Token $token `
    -Body $orderBody `
    -Description "إنشاء أمر جديد"

if ($createOrderResult.Success) {
    $passed++
    $orderId = $createOrderResult.Content.OrderId
    Write-TestDetail "Order ID" $orderId
}
else {
    Write-TestWarning "قد يكون الـ endpoint غير متوفر أو هناك مشكلة في البيانات"
}

# 4.2 اختبار جلب الأوامر (Get Orders)
Write-TestInfo "اختبار 2: جلب الأوامر"
$getOrdersResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/Trading/orders" `
    -Token $token `
    -Description "جلب قائمة الأوامر"

if ($getOrdersResult.Success) {
    $passed++
}
else {
    Write-TestWarning "قد لا يكون الـ endpoint موجود"
}

# 4.3 اختبار الأمان
Write-TestInfo "اختبار 3: اختبار الأمان - بدون Token"
$noAuthResult = Test-ApiEndpoint `
    -Endpoint "/api/Trading/orders" `
    -Description "محاولة الوصول بدون تفويض"

if (-not $noAuthResult.Success) {
    Write-TestSuccess "الأمان يعمل - تم رفض الطلب ✔️"
    $passed++
}
else {
    Write-TestError "مشكلة في الأمان"
    $failed++
}

# 4.4 اختبار التحقق من AiConsent
Write-TestInfo "اختبار 4: التحقق من AiConsent"
$aiConsentData = Get-DatabaseRecord -Query @"
    SELECT AiConsent 
    FROM Accounts 
    WHERE Id = '1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7'
"@ -Description "التحقق من AiConsent"

if ($null -ne $aiConsentData -and $aiConsentData[0].AiConsent -eq 1) {
    Write-TestSuccess "AiConsent مفعل ✔️"
    $passed++
}
else {
    Write-TestWarning "AiConsent غير مفعل - قد تحتاج إلى تفعيله"
    $failed++
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "Trading Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
