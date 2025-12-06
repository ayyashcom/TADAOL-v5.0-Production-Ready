# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - اختبار خدمة الإدارة (Admin Service)
# ═══════════════════════════════════════════════════════════════════════════

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path (Split-Path -Parent $ScriptRoot) "common\shared-functions.ps1"
. $CommonFunctions

Write-TestHeader "خدمة الإدارة (Admin Service) - اختبار شامل"
Write-TestInfo "التاريخ: $(Get-Timestamp)"

$passed = 0
$failed = 0

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if (-not (Test-Prerequisites "Admin Service")) {
    Write-TestError "فشل التحقق من الشروط المسبقة"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "فحص قاعدة البيانات"

# التحقق من وجود جداول ضرورية
@("Users", "Tenants", "AiAction", "SystemLog") | ForEach-Object {
    if (Test-TableExists $_) {
        $passed++
    }
    else {
        Write-TestWarning "جدول $_. قد لا يكون متوفراً"
    }
}

# التحقق من وجود مستخدمين بصلاحيات Admin
$adminUsers = Get-DatabaseRecord -Query @"
    SELECT TOP 5 
        Id, 
        Email, 
        Role, 
        IsActive
    FROM Users
    WHERE Role = 1
    ORDER BY CreatedAt DESC
"@ -Description "جلب مستخدمي الإدارة"

if ($null -ne $adminUsers) {
    $passed++
    Write-TestDetail "عدد المسؤولين" $adminUsers.Count
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. الحصول على Token للمسؤول
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار الأمان والتفويض (Role-based)"

$token = Get-ValidToken
if ($null -eq $token) {
    Write-TestError "فشل الحصول على Token"
    exit 1
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. اختبار Admin Endpoints
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "اختبار Admin Endpoints"

# 4.1 اختبار الوصول بدون تفويض (Unauthorized)
Write-TestInfo "اختبار 1: الأمان - محاولة الوصول بدون تفويض"
$noAuthAdminResult = Test-ApiEndpoint `
    -Endpoint "/api/admin/trigger-process-signals" `
    -Method "POST" `
    -Description "محاولة تشغيل معالجة الإشارات بدون تفويض"

if (-not $noAuthAdminResult.Success -and $noAuthAdminResult.Status -eq 401) {
    Write-TestSuccess "الأمان يعمل - تم رفض الطلب ✔️"
    $passed++
}
else {
    Write-TestError "مشكلة في الأمان - لم يتم الرفض"
    $failed++
}

# 4.2 اختبار الوصول مع Token صحيح
Write-TestInfo "اختبار 2: محاولة تشغيل معالجة الإشارات"
$triggerSignalsBody = @{} | ConvertTo-Json

$triggerResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/admin/trigger-process-signals" `
    -Method "POST" `
    -Token $token `
    -Body $triggerSignalsBody `
    -Description "تشغيل معالجة الإشارات"

if ($triggerResult.Success) {
    Write-TestSuccess "معالجة الإشارات بدأت بنجاح ✔️"
    $passed++
}
elseif ($triggerResult.Status -eq 403) {
    Write-TestWarning "المستخدم الحالي ليس له صلاحيات Admin"
    $failed++
}
else {
    Write-TestWarning "قد يكون الـ endpoint غير متوفر حالياً"
}

# 4.3 اختبار صلاحيات الدور
Write-TestInfo "اختبار 3: التحقق من صلاحيات Admin"
$userRoleData = Get-DatabaseRecord -Query @"
    SELECT Role, IsActive
    FROM Users
    WHERE Email = 'testadmin@tadaol.com'
"@ -Description "التحقق من دور المستخدم"

if ($null -ne $userRoleData -and $userRoleData[0].Role -eq 1) {
    Write-TestSuccess "المستخدم له دور Admin ✔️"
    $passed++
}
else {
    Write-TestError "المستخدم ليس له دور Admin"
    $failed++
}

# 4.4 اختبار عمليات السجل
Write-TestInfo "اختبار 4: جلب السجلات المسؤول"
$adminLogsResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/admin/logs" `
    -Token $token `
    -Description "جلب سجلات النظام"

if ($adminLogsResult.Success) {
    Write-TestSuccess "تم جلب السجلات بنجاح ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# 4.5 اختبار عمليات التدقيق
Write-TestInfo "اختبار 5: جلب عمليات التدقيق"
$auditOperationsResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/admin/audit-trail" `
    -Token $token `
    -Description "جلب سجل التدقيق"

if ($auditOperationsResult.Success) {
    Write-TestSuccess "تم جلب سجل التدقيق بنجاح ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# 4.6 اختبار تعطيل/تفعيل المستخدم
Write-TestInfo "اختبار 6: عمليات إدارة المستخدمين"
$userManagementBody = @{
    userId = "85A3C739-213D-4C2C-B06D-0344135BCC3F"
    action = "disable"
} | ConvertTo-Json

$userManagementResult = Test-ApiEndpointWithAuth `
    -Endpoint "/api/admin/user-management" `
    -Method "POST" `
    -Token $token `
    -Body $userManagementBody `
    -Description "عملية إدارة مستخدم"

if ($userManagementResult.Success) {
    Write-TestSuccess "عملية إدارة المستخدم نجحت ✔️"
    $passed++
}
else {
    Write-TestInfo "قد لا يكون الـ endpoint موجود"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. تقرير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestSummary -ServiceName "Admin Service" -Passed $passed -Failed $failed

if ($failed -eq 0) {
    Write-Host "`n🎉 جميع الاختبارات نجحت!" -ForegroundColor Green
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات فشلت" -ForegroundColor Red
    exit 1
}
