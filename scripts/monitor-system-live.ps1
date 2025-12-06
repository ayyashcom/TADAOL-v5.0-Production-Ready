# ==========================================
# سكريبت مراقبة النظام الحية
# TADAOL v5.0 - Live System Monitor
# ==========================================

# معلومات النظام
$BackendUrl = "http://localhost:7001"
$FrontendUrl = "http://localhost:3000"
$LogFile = "logs\live-monitor-$(Get-Date -Format 'yyyyMMdd-HHmmss').log"

# إنشاء مجلد السجلات إذا لم يكن موجوداً
if (!(Test-Path "logs")) {
    New-Item -ItemType Directory -Path "logs"
}

# دالة كتابة السجلات
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $LogEntry = "[$Timestamp] [$Level] $Message"
    Write-Host $LogEntry -ForegroundColor $(
        switch ($Level) {
            "ERROR" { "Red" }
            "WARN" { "Yellow" }
            "SUCCESS" { "Green" }
            "INFO" { "White" }
            default { "White" }
        }
    )
    Add-Content -Path $LogFile -Value $LogEntry
}

# دالة التحقق من صحة النظام
function Test-SystemHealth {
    try {
        # التحقق من Backend API
        $BackendResponse = Invoke-RestMethod -Uri "$BackendUrl/health/ready" -TimeoutSec 10
        $BackendStatus = $BackendResponse.status
        $DatabaseStatus = ($BackendResponse.checks | Where-Object { $_.name -eq "Database" }).status
        
        # التحقق من Frontend UI
        $FrontendResponse = Invoke-WebRequest -Uri $FrontendUrl -TimeoutSec 10
        $FrontendStatus = if ($FrontendResponse.StatusCode -eq 200) { "OK" } else { "ERROR" }
        
        # التحقق من API Response Time
        $Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        Invoke-RestMethod -Uri "$BackendUrl/health/ready" -TimeoutSec 10 | Out-Null
        $Stopwatch.Stop()
        $ResponseTime = $Stopwatch.ElapsedMilliseconds
        
        return @{
            BackendStatus = $BackendStatus
            DatabaseStatus = $DatabaseStatus
            FrontendStatus = $FrontendStatus
            ResponseTime = $ResponseTime
            Overall = if ($BackendStatus -eq "Healthy" -and $DatabaseStatus -eq "Healthy" -and $FrontendStatus -eq "OK") { "HEALTHY" } else { "UNHEALTHY" }
        }
    }
    catch {
        return @{
            BackendStatus = "ERROR"
            DatabaseStatus = "ERROR"
            FrontendStatus = "ERROR"
            ResponseTime = 9999
            Overall = "ERROR"
        }
    }
}

# دالة مراقبة السجلات الحية
function Monitor-LiveLogs {
    Write-Log "بدء مراقبة السجلات الحية..." "INFO"
    
    # مراقبة سجل Backend
    if (Test-Path "logs\backend.log") {
        Write-Log "مراقبة سجل Backend..." "INFO"
        Get-Content "logs\backend.log" -Tail 10 -Wait | ForEach-Object {
            if ($_ -match "error|Error|ERROR|exception|Exception") {
                Write-Log "Backend Error: $_" "ERROR"
            }
            elseif ($_ -match "warn|Warn|WARNING") {
                Write-Log "Backend Warning: $_" "WARN"
            }
            elseif ($_ -match "Using.*provider|Data provider|Paper trading") {
                Write-Log "Provider Switch: $_" "SUCCESS"
            }
        }
    }
}

# دالة اختبار المستخدم
function Test-UserCredentials {
    try {
        $LoginResponse = Invoke-RestMethod -Uri "$BackendUrl/api/Auth/login" -Method POST -ContentType "application/json" -Body '{
            "email": "testadmin@tadaol.com",
            "password": "Admin123!"
        }' -TimeoutSec 10
        
        $Token = $LoginResponse.token
        if ($Token) {
            Write-Log "تسجيل الدخول ناجح للمستخدم: testadmin@tadaol.com" "SUCCESS"
            return $Token
        }
    }
    catch {
        Write-Log "فشل تسجيل الدخول: $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# دالة اختبار الأداء
function Test-Performance {
    param([string]$Token)
    
    if (-not $Token) {
        Write-Log "لا يوجد Token صالح لاختبار الأداء" "WARN"
        return
    }
    
    try {
        # اختبار Analytics API
        $Stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $AnalyticsResponse = Invoke-RestMethod -Uri "$BackendUrl/api/v1.0/Risk/analytics" -Headers @{
            "Authorization" = "Bearer $Token"
        } -TimeoutSec 10
        $Stopwatch.Stop()
        
        $AnalyticsTime = $Stopwatch.ElapsedMilliseconds
        $Accuracy = $AnalyticsResponse.accuracy
        $TotalTrades = $AnalyticsResponse.totalTrades
        
        Write-Log "اختبار الأداء: Analytics API (${AnalyticsTime}ms, Accuracy: ${Accuracy}%, Trades: ${TotalTrades})" "SUCCESS"
        
        # اختبار إنشاء أمر
        $OrderBody = @{
            symbol = "BTCUSDT"
            side = "BUY"
            quantity = 0.001
            price = 45000
        } | ConvertTo-Json
        
        $Stopwatch.Restart()
        $OrderResponse = Invoke-RestMethod -Uri "$BackendUrl/api/Trading/create-order" -Method POST -ContentType "application/json" -Body $OrderBody -Headers @{
            "Authorization" = "Bearer $Token"
        } -TimeoutSec 10
        $Stopwatch.Stop()
        
        Write-Log "إنشاء أمر: (${Stopwatch.ElapsedMilliseconds}ms, Order ID: $($OrderResponse.orderId))" "SUCCESS"
    }
    catch {
        Write-Log "فشل اختبار الأداء: $($_.Exception.Message)" "ERROR"
    }
}

# ==========================================
# البرنامج الرئيسي للمراقبة
# ==========================================

Write-Log "========================================" "INFO"
Write-Log "بدء مراقبة نظام TADAOL v5.0 الحية" "INFO"
Write-Log "========================================" "INFO"
Write-Log "Backend URL: $BackendUrl" "INFO"
Write-Log "Frontend URL: $FrontendUrl" "INFO"
Write-Log "Log File: $LogFile" "INFO"
Write-Log "========================================" "INFO"

# فحص أولي للنظام
Write-Log "إجراء فحص أولي للنظام..." "INFO"
$InitialHealth = Test-SystemHealth

if ($InitialHealth.Overall -eq "HEALTHY") {
    Write-Log "الفحص الأولي: النظام سليم ✅" "SUCCESS"
}
else {
    Write-Log "الفحص الأولي: النظام يعاني من مشاكل ❌" "ERROR"
    Write-Log "Backend: $($InitialHealth.BackendStatus), Database: $($InitialHealth.DatabaseStatus), Frontend: $($InitialHealth.FrontendStatus)" "ERROR"
}

# اختبار بيانات المستخدم
Write-Log "اختبار بيانات المستخدم..." "INFO"
$UserToken = Test-UserCredentials

if ($UserToken) {
    Write-Log "اختبار الأداء..." "INFO"
    Test-Performance -Token $UserToken
}

Write-Log "========================================" "INFO"
Write-Log "بدء المراقبة المستمرة (اضغط Ctrl+C للإيقاف)" "INFO"
Write-Log "========================================" "INFO"

# المراقبة المستمرة
try {
    while ($true) {
        $Health = Test-SystemHealth
        
        # عرض حالة النظام
        $StatusLine = "[$(Get-Date -Format 'HH:mm:ss')] Status: $($Health.Overall) | Backend: $($Health.BackendStatus) | DB: $($Health.DatabaseStatus) | Frontend: $($Health.FrontendStatus) | RT: $($Health.ResponseTime)ms"
        
        if ($Health.Overall -eq "HEALTHY") {
            Write-Host $StatusLine -ForegroundColor Green
        }
        elseif ($Health.Overall -eq "UNHEALTHY") {
            Write-Host $StatusLine -ForegroundColor Yellow
        }
        else {
            Write-Host $StatusLine -ForegroundColor Red
        }
        
        # تسجيل الحالة
        Write-Log $StatusLine $(if ($Health.Overall -eq "HEALTHY") { "SUCCESS" } elseif ($Health.Overall -eq "UNHEALTHY") { "WARN" } else { "ERROR" })
        
        # التحقق من التنبيهات
        if ($Health.ResponseTime -gt 500) {
            Write-Log "تنبيه: استجابة بطيئة ($($Health.ResponseTime)ms)" "WARN"
        }
        
        if ($Health.BackendStatus -ne "Healthy") {
            Write-Log "تنبيه: Backend API غير سليم ($($Health.BackendStatus))" "ERROR"
        }
        
        if ($Health.DatabaseStatus -ne "Healthy") {
            Write-Log "تنبيه: قاعدة البيانات غير سليمة ($($Health.DatabaseStatus))" "ERROR"
        }
        
        if ($Health.FrontendStatus -ne "OK") {
            Write-Log "تنبيه: Frontend UI غير سليم ($($Health.FrontendStatus))" "ERROR"
        }
        
        # انتظار قبل الفحص التالي
        Start-Sleep 30
    }
}
catch {
    Write-Log "تم إيقاف المراقبة: $($_.Exception.Message)" "INFO"
}

Write-Log "========================================" "INFO"
Write-Log "انتهت مراقبة نظام TADAOL v5.0" "INFO"
Write-Log "========================================" "INFO"
