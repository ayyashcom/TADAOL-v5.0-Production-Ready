# Script لاختبار المهمة 12.0 - Advanced Features Validation

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "المهمة 12.0: اختبار الوظائف المتقدمة" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$baseUrl = "http://localhost:7002"
$maxRetries = 10
$retryCount = 0

# اختبار Health Check
Write-Host "1️⃣ اختبار Health Check..."
do {
    try {
        $response = Invoke-WebRequest -Uri "$baseUrl/health/live" -ErrorAction Stop
        Write-Host "✅ Health Check: Status Code $($response.StatusCode)" -ForegroundColor Green
        break
    }
    catch {
        $retryCount++
        if ($retryCount -ge $maxRetries) {
            Write-Host "❌ فشل الاتصال بـ Health Check" -ForegroundColor Red
            exit 1
        }
        Start-Sleep -Seconds 1
    }
}
while ($retryCount -lt $maxRetries)

Write-Host ""
Write-Host "2️⃣ اختبار Swagger UI..."
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/swagger/index.html" -ErrorAction Stop
    Write-Host "✅ Swagger UI: Status Code $($response.StatusCode)" -ForegroundColor Green
}
catch {
    Write-Host "⚠️ Swagger UI غير متاح: $($_.Exception.Message)" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "3️⃣ اختبار Risk Analytics Endpoint (GET /api/v1.0/Risk/analytics)..."
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/v1.0/Risk/analytics" `
        -Headers @{"Accept" = "application/json"} `
        -ErrorAction Stop
    Write-Host "✅ Risk Analytics: Status Code $($response.StatusCode)" -ForegroundColor Green
    $content = $response.Content | ConvertFrom-Json
    Write-Host "   - Accuracy: $($content.accuracy)%" -ForegroundColor White
    Write-Host "   - Total Trades: $($content.totalTrades)" -ForegroundColor White
    Write-Host "   - Win Rate: $($content.winRate)%" -ForegroundColor White
    Write-Host "   - Avg Daily Return: $($content.avgDailyReturn)" -ForegroundColor White
    Write-Host "   - Max Drawdown: $($content.maxDrawdown)" -ForegroundColor White
    Write-Host ""
    Write-Host "📊 الاستجابة الكاملة:" -ForegroundColor Cyan
    Write-Host ($content | ConvertTo-Json) -ForegroundColor White
}
catch {
    Write-Host "❌ فشل الوصول إلى Risk Analytics: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "4️⃣ محاولة اختبار Admin Endpoint (POST /api/admin/trigger-process-signals)..."
Write-Host "⚠️ ملاحظة: هذا الـ endpoint يتطلب token بدون تفويض (Admin role)" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "$baseUrl/api/admin/trigger-process-signals" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -ErrorAction Stop
    Write-Host "✅ Admin Endpoint: Status Code $($response.StatusCode)" -ForegroundColor Green
    $content = $response.Content | ConvertFrom-Json
    Write-Host "   - Message: $($content.message)" -ForegroundColor White
}
catch [System.Net.WebException] {
    $statusCode = $_.Exception.Response.StatusCode
    Write-Host "⚠️ Admin Endpoint: Status Code $statusCode (متوقع - يحتاج Token)" -ForegroundColor Yellow
}
catch {
    Write-Host "❌ خطأ غير متوقع: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "✅ انتهى الاختبار" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
