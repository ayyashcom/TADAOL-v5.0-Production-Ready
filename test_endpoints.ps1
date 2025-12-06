# Test Login Endpoint
Write-Host "Testing POST /api/Auth/login..." -ForegroundColor Yellow
$loginBody = @{
    email = "admin@test.com"
    password = "Admin123!"
} | ConvertTo-Json

try {
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/Auth/login" -Method Post -ContentType "application/json" -Body $loginBody
    Write-Host "✅ Login SUCCESS - Status Code: 200 OK" -ForegroundColor Green
    Write-Host "Response: $($loginResponse | ConvertTo-Json -Depth 10)" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Login FAILED - Status Code: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + "="*50 + "`n"

# Test Create Order Endpoint
Write-Host "Testing POST /api/Trading/create-order..." -ForegroundColor Yellow
$orderBody = @{
    symbol = "BTCUSDT"
    side = "BUY"
    quantity = 0.001
    price = 45000
    requireApproval = $false
} | ConvertTo-Json

try {
    $orderResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/Trading/create-order" -Method Post -ContentType "application/json" -Body $orderBody
    Write-Host "✅ Create Order SUCCESS - Status Code: 201 Created" -ForegroundColor Green
    Write-Host "Response: $($orderResponse | ConvertTo-Json -Depth 10)" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Create Order FAILED - Status Code: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + "="*50 + "`n"

# Test Get Orders Endpoint
Write-Host "Testing GET /api/Trading/orders..." -ForegroundColor Yellow

try {
    $ordersResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/Trading/orders" -Method Get
    Write-Host "✅ Get Orders SUCCESS - Status Code: 200 OK" -ForegroundColor Green
    Write-Host "Orders Count: $($ordersResponse.Count)" -ForegroundColor Cyan
    Write-Host "First Order: $($ordersResponse[0] | ConvertTo-Json -Depth 5)" -ForegroundColor Cyan
} catch {
    Write-Host "❌ Get Orders FAILED - Status Code: $($_.Exception.Response.StatusCode)" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n" + "="*50 + "`n"
Write-Host "SMOKE TEST COMPLETED!" -ForegroundColor Magenta
