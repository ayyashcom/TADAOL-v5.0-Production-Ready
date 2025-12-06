# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API - السكريبت المتسلسل الرئيسي
# اختبار جميع الخدمات بالتسلسل مع ضمان الأمان والمصادقة
# ═══════════════════════════════════════════════════════════════════════════

param(
    [switch]$FullReport = $false,
    [switch]$SkipFailures = $false
)

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# إعدادات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$CommonFunctions = Join-Path $ScriptRoot "common\shared-functions.ps1"
. $CommonFunctions

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# المتغيرات العامة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$results = @{
    AuthService     = @{ Passed = 0; Failed = 0; Status = "Not Run" }
    AccountService  = @{ Passed = 0; Failed = 0; Status = "Not Run" }
    TradingService  = @{ Passed = 0; Failed = 0; Status = "Not Run" }
    RiskService     = @{ Passed = 0; Failed = 0; Status = "Not Run" }
    AdminService    = @{ Passed = 0; Failed = 0; Status = "Not Run" }
    AiService       = @{ Passed = 0; Failed = 0; Status = "Not Run" }
}

$totalStartTime = Get-Date

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# دالة تنفيذ اختبار الخدمة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Invoke-ServiceTest {
    param(
        [string]$ServiceName,
        [string]$ScriptPath,
        [string]$ResultKey
    )
    
    Write-TestHeader "تشغيل اختبار $ServiceName"
    Write-TestInfo "الوقت: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')"
    
    $startTime = Get-Date
    
    try {
        # تنفيذ السكريبت
        & $ScriptPath
        
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        
        Write-TestSuccess "اكتمل $ServiceName بنجاح (${duration} ثانية)"
        
        $results[$ResultKey].Status = "Success"
        return $true
    }
    catch {
        $endTime = Get-Date
        $duration = ($endTime - $startTime).TotalSeconds
        
        $errorMsg = $_.Exception.Message
        Write-TestError "فشل $ServiceName``: $errorMsg (${duration} ثانية)"
        
        $results[$ResultKey].Status = "Failed"
        return $false
    }
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# البداية
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-Host "`n" -ForegroundColor Cyan
Write-Host "╔════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Magenta
Write-Host "║                                                                            ║" -ForegroundColor Magenta
Write-Host "║   🚀 TADAOL API - السكريبت المتسلسل الرئيسي لاختبار جميع الخدمات 🚀        ║" -ForegroundColor Magenta
Write-Host "║                                                                            ║" -ForegroundColor Magenta
Write-Host "║   التاريخ: $(Get-Timestamp)" -ForegroundColor Magenta
Write-Host "║                                                                            ║" -ForegroundColor Magenta
Write-Host "╚════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Magenta
Write-Host ""

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. التحقق من الشروط المسبقة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "التحقق من الشروط المسبقة للنظام"

$prerequisitesFailed = $false

# فحص الاتصال بقاعدة البيانات
if (-not (Test-DatabaseConnection)) {
    Write-TestError "فشل الاتصال بقاعدة البيانات - لا يمكن متابعة الاختبارات"
    $prerequisitesFailed = $true
}

# فحص الاتصال بـ API
try {
    $null = Invoke-WebRequest -Uri "$ApiBaseUrl/health/live" -TimeoutSec $ApiTimeout -ErrorAction Stop
    Write-TestSuccess "API يعمل على: $ApiBaseUrl ✔️"
}
catch {
    Write-TestError "فشل الاتصال بـ API على: $ApiBaseUrl"
    $prerequisitesFailed = $true
}

if ($prerequisitesFailed) {
    Write-TestError "`nفشل التحقق من الشروط المسبقة - توقف الاختبارات"
    exit 1
}

Write-TestSuccess "جميع الشروط المسبقة متوفرة ✔️`n"

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. تنفيذ الاختبارات بالتسلسل
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Write-TestHeader "تنفيذ الاختبارات بالتسلسل"
Write-TestInfo "ترتيب الاختبارات:`n  1️⃣ خدمة المصادقة (Authentication)`n  2️⃣ خدمة الحسابات (Accounts)`n  3️⃣ خدمة التداول (Trading)`n  4️⃣ خدمة المخاطر (Risk)`n  5️⃣ خدمة الإدارة (Admin)`n  6️⃣ خدمة الذكاء الاصطناعي (AI)"

$allTestsFailed = @()

# 1. خدمة المصادقة (يجب أن تكون الأولى)
Write-TestHeader "المرحلة 1/6: خدمة المصادقة"
$authScript = Join-Path $ScriptRoot "auth-service\test-auth-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "Auth Service" -ScriptPath $authScript -ResultKey "AuthService")) {
    $allTestsFailed += "AuthService"
    if (-not $SkipFailures) {
        Write-TestError "توقف عند فشل خدمة المصادقة"
        exit 1
    }
}

# 2. خدمة الحسابات
Write-TestHeader "المرحلة 2/6: خدمة الحسابات"
$accountScript = Join-Path $ScriptRoot "account-service\test-account-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "Account Service" -ScriptPath $accountScript -ResultKey "AccountService")) {
    $allTestsFailed += "AccountService"
    if (-not $SkipFailures) {
        Write-TestError "توقف عند فشل خدمة الحسابات"
        exit 1
    }
}

# 3. خدمة التداول
Write-TestHeader "المرحلة 3/6: خدمة التداول"
$tradingScript = Join-Path $ScriptRoot "trading-service\test-trading-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "Trading Service" -ScriptPath $tradingScript -ResultKey "TradingService")) {
    $allTestsFailed += "TradingService"
    if (-not $SkipFailures) {
        Write-TestError "توقف عند فشل خدمة التداول"
        exit 1
    }
}

# 4. خدمة المخاطر
Write-TestHeader "المرحلة 4/6: خدمة المخاطر"
$riskScript = Join-Path $ScriptRoot "risk-service\test-risk-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "Risk Service" -ScriptPath $riskScript -ResultKey "RiskService")) {
    $allTestsFailed += "RiskService"
    if (-not $SkipFailures) {
        Write-TestError "توقف عند فشل خدمة المخاطر"
        exit 1
    }
}

# 5. خدمة الإدارة
Write-TestHeader "المرحلة 5/6: خدمة الإدارة"
$adminScript = Join-Path $ScriptRoot "admin-service\test-admin-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "Admin Service" -ScriptPath $adminScript -ResultKey "AdminService")) {
    $allTestsFailed += "AdminService"
    if (-not $SkipFailures) {
        Write-TestError "توقف عند فشل خدمة الإدارة"
        exit 1
    }
}

# 6. خدمة الذكاء الاصطناعي
Write-TestHeader "المرحلة 6/6: خدمة الذكاء الاصطناعي"
$aiScript = Join-Path $ScriptRoot "ai-service\test-ai-service.ps1"
if (-not (Invoke-ServiceTest -ServiceName "AI Service" -ScriptPath $aiScript -ResultKey "AiService")) {
    $allTestsFailed += "AiService"
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. تقرير النتائج النهائي
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$totalEndTime = Get-Date
$totalDuration = ($totalEndTime - $totalStartTime).TotalSeconds

Write-Host "`n" -ForegroundColor Cyan
Write-TestHeader "📊 التقرير النهائي الشامل"

Write-Host "`n╔════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Yellow
Write-Host "║                           ملخص نتائج الاختبارات                             ║" -ForegroundColor Yellow
Write-Host "╠════════════════════════════════════════════════════════════════════════════╣" -ForegroundColor Yellow

$successCount = 0
$failureCount = 0

foreach ($service in $results.Keys) {
    $status = $results[$service].Status
    
    if ($status -eq "Success") {
        Write-Host "║ ✅ $service : نجح                                                    ║" -ForegroundColor Green
        $successCount++
    }
    elseif ($status -eq "Failed") {
        Write-Host "║ ❌ $service : فشل                                                     ║" -ForegroundColor Red
        $failureCount++
    }
    else {
        Write-Host "║ ⏭️  $service : لم يتم تشغيله                                            ║" -ForegroundColor Gray
    }
}

Write-Host "╠════════════════════════════════════════════════════════════════════════════╣" -ForegroundColor Yellow
Write-Host "║ إجمالي الخدمات: $(($results.Keys).Count)                                             ║" -ForegroundColor Cyan
Write-Host "║ ✅ نجح: $successCount                                                            ║" -ForegroundColor Green
Write-Host "║ ❌ فشل: $failureCount                                                            ║" -ForegroundColor Red
Write-Host "║ ⏱️  الوقت الإجمالي: $([Math]::Round($totalDuration, 2)) ثانية                           ║" -ForegroundColor Cyan
Write-Host "║ 📍 التاريخ: $(Get-Timestamp)      ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Yellow

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. الحكم النهائي
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

if ($failureCount -eq 0 -and $successCount -eq 6) {
    Write-Host "`n🎉 جميع الخدمات تمت اختبارها بنجاح!" -ForegroundColor Green
    Write-Host "✅ النظام جاهز للإنتاج" -ForegroundColor Green
    
    Write-Host "`n╔════════════════════════════════════════════════════════════════════════════╗" -ForegroundColor Green
    Write-Host "║                          🟢 جميع الاختبارات نجحت 🟢                          ║" -ForegroundColor Green
    Write-Host "║                                                                            ║" -ForegroundColor Green
    Write-Host "║  ✅ قاعدة البيانات: جاهزة                                                  ║" -ForegroundColor Green
    Write-Host "║  ✅ الأمان: مطبق بشكل صحيح                                                 ║" -ForegroundColor Green
    Write-Host "║  ✅ جميع الخدمات: تعمل بشكل صحيح                                            ║" -ForegroundColor Green
    Write-Host "║  ✅ المصادقة والتفويض: يعمل                                                ║" -ForegroundColor Green
    Write-Host "║                                                                            ║" -ForegroundColor Green
    Write-Host "╚════════════════════════════════════════════════════════════════════════════╝" -ForegroundColor Green
    
    exit 0
}
else {
    Write-Host "`n⚠️  بعض الاختبارات لم تنجح" -ForegroundColor Red
    Write-Host "❌ الخدمات الفاشلة:" -ForegroundColor Red
    foreach ($failed in $allTestsFailed) {
        Write-Host "   - $failed" -ForegroundColor Red
    }
    
    exit 1
}
