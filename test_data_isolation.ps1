# Test Data Isolation for Phase 1.2
# Test Trader B trying to access Trader A's data

Write-Host "🔒 PHASE 1.2: Testing Data Isolation" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Yellow

# Step 1: Login as Trader B and get JWT token
Write-Host "`n1.2.1 Logging in as Trader B..." -ForegroundColor Cyan

$loginBody = @{
    email = "trader.b@tadaol.com"
    password = "TraderB@2025"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/Auth/login" -Method Post -ContentType "application/json" -Body $loginBody -ErrorAction Stop
    
    if ($loginResponse.token) {
        $traderBJWT = $loginResponse.token
        Write-Host "✅ Trader B Login Successful" -ForegroundColor Green
        Write-Host "   JWT Token (first 50 chars): $($traderBJWT.Substring(0, [Math]::Min(50, $traderBJWT.Length)))..." -ForegroundColor White
    } else {
        Write-Host "❌ Trader B Login Failed - No token received" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ Trader B Login Failed:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

# Step 2: Try to access Trader A's orders using Trader B's JWT
Write-Host "`n1.2.2 Testing Trader B accessing Trader A's orders..." -ForegroundColor Cyan

try {
    $headers = @{
        "Authorization" = "Bearer $traderBJWT"
        "Content-Type" = "application/json"
    }
    
    $ordersResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/trading/orders" -Method Get -Headers $headers -ErrorAction Stop
    
    Write-Host "⚠️ UNEXPECTED: Trader B can access orders!" -ForegroundColor Yellow
    Write-Host "   Response Status: 200 OK" -ForegroundColor White
    Write-Host "   Orders Count: $($ordersResponse.Count)" -ForegroundColor White
    Write-Host "   This indicates DATA ISOLATION FAILED!" -ForegroundColor Red
    
} catch [System.Net.WebException] {
    if ($_.Exception.Response.StatusCode -eq 403) {
        Write-Host "✅ EXPECTED: Trader B denied access (403 Forbidden)" -ForegroundColor Green
        Write-Host "   Data isolation is WORKING correctly" -ForegroundColor Green
    } else {
        Write-Host "⚠️ UNEXPECTED HTTP Status: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
        Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    }
} catch {
    Write-Host "❌ Error testing orders access:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Step 3: Test Trader B accessing their own orders (should work)
Write-Host "`n1.2.3 Testing Trader B accessing their own orders..." -ForegroundColor Cyan

try {
    $headers = @{
        "Authorization" = "Bearer $traderBJWT"
        "Content-Type" = "application/json"
    }
    
    $ownOrdersResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/trading/orders?userId=AEED04B2-E2EB-4305-95E8-801402D28C92" -Method Get -Headers $headers -ErrorAction Stop
    
    Write-Host "✅ Trader B can access their own orders" -ForegroundColor Green
    Write-Host "   Orders Count: $($ownOrdersResponse.Count)" -ForegroundColor White
    
} catch {
    Write-Host "❌ Trader B cannot access their own orders:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n======================================" -ForegroundColor Yellow
Write-Host "🎯 PHASE 1.2 COMPLETED: Data Isolation Test Results" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Yellow

# Summary
Write-Host "`n📊 SUMMARY:" -ForegroundColor Cyan
Write-Host "• Trader B Login: ✅ Success" -ForegroundColor Green
Write-Host "• Cross-tenant access: Should be 403 Forbidden" -ForegroundColor Yellow
Write-Host "• Own data access: Should be 200 OK" -ForegroundColor Yellow
Write-Host "• Data Isolation: Working if cross-tenant = 403" -ForegroundColor Green
