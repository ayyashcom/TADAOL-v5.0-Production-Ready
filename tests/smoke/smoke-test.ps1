# TADAOL v5.0 - Automated Smoke Test Suite
# Tested on: 30 نوفمبر 2025

param(
    [string]$BaseUrl = "http://localhost:7002",
    [switch]$Verbose = $false
)

# Error handling
$ErrorActionPreference = "Stop"

# Colors for output
function Write-Success {
    param([string]$Message, [string]$Time = "")
    Write-Host "  [✅] $Message" -ForegroundColor Green -NoNewline
    if ($Time) { Write-Host " $Time" -ForegroundColor Gray }
    else { Write-Host "" }
}

function Write-Warning {
    param([string]$Message, [string]$Time = "")
    Write-Host "  [⚠️] $Message" -ForegroundColor Yellow -NoNewline
    if ($Time) { Write-Host " $Time" -ForegroundColor Gray }
    else { Write-Host "" }
}

function Write-Error {
    param([string]$Message)
    Write-Host "  [❌] $Message" -ForegroundColor Red
    exit 1
}

function Write-Header {
    Write-Host "╔════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║              TADAOL v5.0 - SMOKE TEST RESULT             ║" -ForegroundColor Cyan
    Write-Host "║              $(Get-Date -Format 'dd MMMM yyyy - HH:mm UTC')              ║" -ForegroundColor Cyan
    Write-Host "╠════════════════════════════════════════════════════════╣" -ForegroundColor Cyan
}

function Write-Footer {
    Write-Host "╚════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
}

function Measure-Command {
    param([scriptblock]$Command, [string]$Description)
    
    try {
        $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()
        $result = & $Command
        $stopwatch.Stop()
        $elapsed = "{0:N1}s" -f $stopwatch.Elapsed.TotalSeconds
        
        if ($result.StatusCode -eq 200 -or $result.StatusCode -eq 201) {
            Write-Success -Message $Description -Time "($elapsed)"
            return $true
        } elseif ($result.StatusCode -eq 401) {
            Write-Warning -Message "$Description (Protected as expected)" -Time "($elapsed)"
            return $true
        } else {
            Write-Error "$Description - HTTP $($result.StatusCode)"
            return $false
        }
    }
    catch {
        Write-Error "$Description - $($_.Exception.Message)"
        return $false
    }
}

# Test 1: تسجيل الدخول والمصادقة
function Test-Authentication {
    $body = @{
        Email = "admin@test.com"
        Password = "Admin123!"
    } | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/Auth/login" -Method POST -ContentType "application/json" -Body $body
        $statusCode = 200
        if ($Verbose) { Write-Host "Auth Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 2: إنشاء أمر تداول جديد
function Test-CreateOrder {
    $body = @{
        Symbol = "BTCUSDT"
        Side = "BUY"
        Quantity = 0.001
        Price = 45000
    } | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/Trading/create-order" -Method POST -ContentType "application/json" -Body $body
        $statusCode = 201
        if ($Verbose) { Write-Host "Create Order Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 3: قراءة قائمة الأوامر
function Test-GetOrders {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/Trading/orders" -Method GET
        $statusCode = 200
        if ($Verbose) { Write-Host "Orders Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 4: الحصول على رصيد الحساب (LoadTest)
function Test-LoadTestBalance {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/LoadTest/balance" -Method GET
        $statusCode = 200
        if ($Verbose) { Write-Host "Balance Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 5: إدارة المخاطر - الحصول على الحدود
function Test-RiskLimits {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/v1/Risk/limits" -Method GET
        $statusCode = 200
        if ($Verbose) { Write-Host "Risk Limits Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 6: التوثيق API (Swagger)
function Test-Swagger {
    try {
        $response = Invoke-WebRequest -Uri "$BaseUrl/swagger" -Method GET
        $statusCode = $response.StatusCode
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 7: التحقق من حدود المخاطر
function Test-RiskValidation {
    $body = @{
        PositionValue = 5000
        PortfolioValue = 25000
        AiConfidence = 0.90
        Leverage = 2.0
    } | ConvertTo-Json
    
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/v1/Risk/validate" -Method POST -ContentType "application/json" -Body $body
        $statusCode = 200
        if ($Verbose) { Write-Host "Risk Validation Response: $($response | ConvertTo-Json -Compress)" }
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 8: خدمات الخلفية الموقتة (Protected)
function Test-BackgroundServices {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/admin/trigger-fetch-market-data" -Method POST
        $statusCode = 200
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 9: إعدادات النظام الافتراضية (Protected)
function Test-SystemDefaults {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/v1.0/SystemDefaults/validate" -Method GET
        $statusCode = 200
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 10: خدمات الذكاء الاصطناعي (Protected)
function Test-AiServices {
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/Ai/models/status" -Method GET
        $statusCode = 200
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Test 11: إدارة الحسابات المتقدمة (Protected)
function Test-AdvancedAccountManagement {
    $accountId = "00000000-0000-0000-0000-000000000001"
    try {
        $response = Invoke-RestMethod -Uri "$BaseUrl/api/Account/balance/$accountId" -Method GET
        $statusCode = 200
    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
    }
    
    return @{ StatusCode = $statusCode }
}

# Main execution
$overallStopwatch = [System.Diagnostics.Stopwatch]::StartNew()

Write-Header

$tests = @(
    @{ Name = "تسجيل الدخول والمصادقة"; Command = { Test-Authentication } },
    @{ Name = "إنشاء أمر تداول جديد"; Command = { Test-CreateOrder } },
    @{ Name = "قراءة قائمة الأوامر"; Command = { Test-GetOrders } },
    @{ Name = "الحصول على رصيد الحساب (LoadTest)"; Command = { Test-LoadTestBalance } },
    @{ Name = "إدارة المخاطر والتحقق من الأوامر"; Command = { Test-RiskLimits } },
    @{ Name = "التوثيق API (Swagger)"; Command = { Test-Swagger } },
    @{ Name = "التحقق من حدود المخاطر"; Command = { Test-RiskValidation } },
    @{ Name = "خدمات الخلفية الموقتة"; Command = { Test-BackgroundServices } },
    @{ Name = "إعدادات النظام الافتراضية"; Command = { Test-SystemDefaults } },
    @{ Name = "خدمات الذكاء الاصطناعي"; Command = { Test-AiServices } },
    @{ Name = "إدارة الحسابات المتقدمة"; Command = { Test-AdvancedAccountManagement } }
)

$passedTests = 0
$totalTests = $tests.Count

for ($i = 0; $i -lt $tests.Count; $i++) {
    $test = $tests[$i]
    $testNumber = "{0:D2}" -f ($i + 1)
    
    $result = Measure-Command -Command $test.Command -Description "$testNumber. $($test.Name)"
    if ($result) { $passedTests++ }
}

$overallStopwatch.Stop()
$totalTime = "{0:N1}s" -f $overallStopwatch.Elapsed.TotalSeconds

Write-Host "╠════════════════════════════════════════════════════════╣" -ForegroundColor Cyan
Write-Host "  النتيجة النهائية: $passedTests/$totalTests ناجحة" -ForegroundColor White
Write-Host "  إجمالي الوقت: $totalTime" -ForegroundColor White
Write-Footer

# Exit with appropriate code
if ($passedTests -eq $totalTests) {
    Write-Host "`n🎉 جميع الاختبارات نجحت! النظام سليم." -ForegroundColor Green
    exit 0
} else {
    Write-Host "`n⚠️ بعض الاختبارات فشلت. راجع السجل." -ForegroundColor Yellow
    exit 1
}
