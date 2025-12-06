# Test Registration API for Phase 1 Users
# Create 3 users with separate tenant IDs

Write-Host "🔐 PHASE 1: Creating 3 Test Users for Multi-Tenancy Testing" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Yellow

# Test 1: Create Admin User
Write-Host "`n1.1 Creating Admin User..." -ForegroundColor Cyan
$adminBody = @{
    email = "admin@tadaol.com"
    password = "Admin@2025"
    firstName = "Admin"
    lastName = "User"
    role = "Admin"
} | ConvertTo-Json

try {
    $adminResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/authcontrollerextended/register" -Method Post -ContentType "application/json" -Body $adminBody -ErrorAction Stop
    Write-Host "✅ Admin User Created:" -ForegroundColor Green
    Write-Host "   UserId: $($adminResponse.userId)" -ForegroundColor White
    Write-Host "   TenantId: $($adminResponse.tenantId)" -ForegroundColor White
    Write-Host "   Email: $($adminResponse.email)" -ForegroundColor White
} catch {
    Write-Host "❌ Admin User Creation Failed:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Create Trader A User
Write-Host "`n1.2 Creating Trader A User..." -ForegroundColor Cyan
$traderABody = @{
    email = "trader.a@tadaol.com"
    password = "TraderA@2025"
    firstName = "Trader"
    lastName = "A"
    role = "Trader"
} | ConvertTo-Json

try {
    $traderAResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/authcontrollerextended/register" -Method Post -ContentType "application/json" -Body $traderABody -ErrorAction Stop
    Write-Host "✅ Trader A User Created:" -ForegroundColor Green
    Write-Host "   UserId: $($traderAResponse.userId)" -ForegroundColor White
    Write-Host "   TenantId: $($traderAResponse.tenantId)" -ForegroundColor White
    Write-Host "   Email: $($traderAResponse.email)" -ForegroundColor White
} catch {
    Write-Host "❌ Trader A User Creation Failed:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 3: Create Trader B User
Write-Host "`n1.3 Creating Trader B User..." -ForegroundColor Cyan
$traderBBody = @{
    email = "trader.b@tadaol.com"
    password = "TraderB@2025"
    firstName = "Trader"
    lastName = "B"
    role = "Trader"
} | ConvertTo-Json

try {
    $traderBResponse = Invoke-RestMethod -Uri "http://localhost:7001/api/authcontrollerextended/register" -Method Post -ContentType "application/json" -Body $traderBBody -ErrorAction Stop
    Write-Host "✅ Trader B User Created:" -ForegroundColor Green
    Write-Host "   UserId: $($traderBResponse.userId)" -ForegroundColor White
    Write-Host "   TenantId: $($traderBResponse.tenantId)" -ForegroundColor White
    Write-Host "   Email: $($traderBResponse.email)" -ForegroundColor White
} catch {
    Write-Host "❌ Trader B User Creation Failed:" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n================================================" -ForegroundColor Yellow
Write-Host "🎯 PHASE 1.1 COMPLETED: User Creation Results" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Yellow
