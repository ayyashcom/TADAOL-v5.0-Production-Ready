# Monitor Trading Activity Script
# TADAOL v5.0 - Phase 5 Live Trading Monitor

Write-Host "🚀 TADAOL v5.0 - Live Trading Monitor" -ForegroundColor Green
Write-Host "=====================================" -ForegroundColor Yellow

# Check Backend Health
Write-Host "`n1. Checking Backend Health..." -ForegroundColor Cyan
try {
    $health = Invoke-RestMethod -Uri "http://localhost:7001/health" -Method GET
    Write-Host "✅ Backend Status: $($health.status)" -ForegroundColor Green
} catch {
    Write-Host "❌ Backend Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Check for Trading Activity
Write-Host "`n2. Checking Trading Activity..." -ForegroundColor Cyan
try {
    $positions = Invoke-RestMethod -Uri "http://localhost:7001/api/positions" -Method GET
    Write-Host "📊 Active Positions: $($positions.Count)" -ForegroundColor Yellow
    if ($positions.Count -gt 0) {
        $positions | ForEach-Object {
            Write-Host "   - $($_.Symbol): $($_.Side) $($_.Quantity) @ $($_.EntryPrice)" -ForegroundColor White
        }
    }
} catch {
    Write-Host "❌ Positions Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Trigger Scalping
Write-Host "`n3. Triggering Scalping Job..." -ForegroundColor Cyan
try {
    $response = Invoke-RestMethod -Uri "http://localhost:7001/api/admin/trigger-scalping" -Method POST
    Write-Host "✅ Scalping Triggered: $response" -ForegroundColor Green
} catch {
    Write-Host "❌ Scalping Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Monitor for 60 seconds
Write-Host "`n4. Monitoring for 60 seconds..." -ForegroundColor Cyan
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 1
    Write-Host -NoNewline "."
    
    if ($i % 10 -eq 0) {
        try {
            $health = Invoke-RestMethod -Uri "http://localhost:7001/health" -Method GET
            if ($health.status -eq "Healthy") {
                Write-Host "`n✅ System Healthy at $i seconds" -ForegroundColor Green
            }
        } catch {
            Write-Host "`n❌ System Error at $i seconds" -ForegroundColor Red
        }
    }
}

Write-Host "`n`n5. Final Check..." -ForegroundColor Cyan
try {
    $positions = Invoke-RestMethod -Uri "http://localhost:7001/api/positions" -Method GET
    Write-Host "📊 Final Positions Count: $($positions.Count)" -ForegroundColor Yellow
    
    if ($positions.Count -gt 0) {
        Write-Host "🎉 TRADING ACTIVITY DETECTED!" -ForegroundColor Green
        $positions | ForEach-Object {
            Write-Host "   📈 $($_.Symbol): $($_.Side) $($_.Quantity) @ $($_.EntryPrice) | P&L: $($_.UnrealizedPnL)" -ForegroundColor White
        }
    } else {
        Write-Host "⚠️ No trading activity detected" -ForegroundColor Yellow
    }
} catch {
    Write-Host "❌ Final Check Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n🏁 Monitoring Complete!" -ForegroundColor Green
