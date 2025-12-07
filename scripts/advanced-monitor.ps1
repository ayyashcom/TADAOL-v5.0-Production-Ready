# Advanced Long-Running Monitor for TADAOL v5.0
# مراقبة متقدمة للنظام على مدار 24/7
# Created: 2025-12-06 20:40:00 UTC
# Purpose: Monitor all system components with automatic healing

param(
    [int]$IntervalSeconds = 60,
    [string]$LogFile = "logs/advanced-monitor-$(Get-Date -Format 'yyyy-MM-dd').log",
    [string]$ApiUrl = "http://localhost:7001",
    [switch]$NonStop
)

# Initialize
$ErrorActionPreference = "Continue"
$StartTime = Get-Date
$LogFileDir = Split-Path $LogFile -Parent
if (!(Test-Path $LogFileDir)) { New-Item -ItemType Directory -Path $LogFileDir -Force | Out-Null }

# Logging Function
function Write-Log {
    param([string]$Message, [string]$Level = "INFO")
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $LogEntry = "[$Timestamp] [$Level] $Message"
    Write-Host $LogEntry -ForegroundColor $(switch($Level) { "ERROR" {"Red"} "WARN" {"Yellow"} "SUCCESS" {"Green"} default {"White"} })
    Add-Content -Path $LogFile -Value $LogEntry
}

# System Health Checks
function Test-ApiHealth {
    try {
        $Response = Invoke-RestMethod -Uri "$ApiUrl/health" -Method Get -TimeoutSec 10
        if ($Response.status -eq "Healthy") {
            Write-Log "API Health Check: SUCCESS - Response time: $Response.totalResponseTime ms" "SUCCESS"
            return $true
        } else {
            Write-Log "API Health Check: FAILED - Status: $($Response.status)" "ERROR"
            return $false
        }
    } catch {
        Write-Log "API Health Check: FAILED - Exception: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Test-DatabaseHealth {
    try {
        $Response = Invoke-RestMethod -Uri "$ApiUrl/health/db" -Method Get -TimeoutSec 10
        if ($Response.status -eq "Healthy") {
            Write-Log "Database Health Check: SUCCESS - $($Response.databaseConnection.result)" "SUCCESS"
            return $true
        } else {
            Write-Log "Database Health Check: FAILED - Status: $($Response.status)" "ERROR"
            return $false
        }
    } catch {
        Write-Log "Database Health Check: FAILED - Exception: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Test-SystemResources {
    $CPU = Get-WmiObject -Class Win32_Processor | Measure-Object -Property LoadPercentage -Average | Select-Object -ExpandProperty Average
    $Memory = Get-WmiObject -Class Win32_OperatingSystem
    $MemoryUsed = [math]::Round((($Memory.TotalVisibleMemorySize - $Memory.FreePhysicalMemory) / $Memory.TotalVisibleMemorySize) * 100, 2)
    
    Write-Log "System Resources - CPU: $CPU%, Memory: $MemoryUsed%"
    
    if ($CPU -gt 80) { Write-Log "High CPU Usage Detected: $CPU%" "WARN" }
    if ($MemoryUsed -gt 80) { Write-Log "High Memory Usage Detected: $MemoryUsed%" "WARN" }
    
    return ($CPU -lt 90 -and $MemoryUsed -lt 90)
}

function Test-ActiveUsers {
    try {
        # Check if our test users are still active
        $Query = "SELECT COUNT(*) as active_users FROM Users WHERE IsActive = true AND CreatedAt >= CURRENT_DATE - INTERVAL '7 days'"
        $Result = cmd /c "C:\PROGRA~1\PostgreSQL\17\bin\psql.exe -h localhost -U postgres -d tadaol_db -t -c `"$Query`"" 2>$null
        $ActiveUsers = [int]$Result.Trim()
        
        Write-Log "Active Users Check: $ActiveUsers users active in last 7 days"
        return ($ActiveUsers -ge 10) # We created 10 test users
    } catch {
        Write-Log "Active Users Check: FAILED - Exception: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Test-TelegramNotifications {
    try {
        # Check if Telegram chat IDs are configured
        $Query = "SELECT COUNT(*) as telegram_enabled FROM Users WHERE TelegramChatId IS NOT NULL AND TelegramChatId != ''"
        $Result = cmd /c "C:\PROGRA~1\PostgreSQL\17\bin\psql.exe -h localhost -U postgres -d tadaol_db -t -c `"$Query`"" 2>$null
        $TelegramEnabled = [int]$Result.Trim()
        
        Write-Log "Telegram Notifications: $TelegramEnabled users configured"
        return ($TelegramEnabled -ge 5) # At least half should have Telegram
    } catch {
        Write-Log "Telegram Notifications Check: FAILED - Exception: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Test-TradingActivity {
    try {
        # Check recent trading activity
        $Query = "SELECT COUNT(*) as recent_trades FROM Trades WHERE CreatedAt >= NOW() - INTERVAL '1 hour'"
        $Result = cmd /c "C:\PROGRA~1\PostgreSQL\17\bin\psql.exe -h localhost -U postgres -d tadaol_db -t -c `"$Query`"" 2>$null
        $RecentTrades = [int]$Result.Trim()
        
        Write-Log "Trading Activity: $RecentTrades trades in last hour"
        return $true # Any number is fine for now
    } catch {
        Write-Log "Trading Activity Check: FAILED - Exception: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

# Automatic Healing Functions
function Restart-ApiService {
    Write-Log "Attempting to restart API service..." "WARN"
    try {
        # Kill existing process
        Get-Process -Name "Tadaol.API" -ErrorAction SilentlyContinue | Stop-Process -Force
        Start-Sleep -Seconds 5
        
        # Restart the service
        Start-Process -FilePath "dotnet" -ArgumentList "run --project src/Tadaol.API/Tadaol.API.csproj" -WorkingDirectory (Get-Location) -WindowStyle Hidden
        Start-Sleep -Seconds 10
        
        Write-Log "API service restart initiated" "SUCCESS"
        return $true
    } catch {
        Write-Log "Failed to restart API service: $($_.Exception.Message)" "ERROR"
        return $false
    }
}

function Send-Alert {
    param([string]$Message, [string]$Severity = "ERROR")
    
    # Log the alert
    Write-Log "ALERT: $Message" $Severity
    
    # Here you could add email, Slack, or other notification methods
    # For now, just create an alert file
    $AlertFile = "alerts/alert-$(Get-Date -Format 'yyyy-MM-dd-HH-mm-ss').txt"
    $AlertDir = Split-Path $AlertFile -Parent
    if (!(Test-Path $AlertDir)) { New-Item -ItemType Directory -Path $AlertDir -Force | Out-Null }
    
    $AlertContent = @"
Timestamp: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
Severity: $Severity
Message: $Message
System: TADAOL v5.0
"@
    
    Set-Content -Path $AlertFile -Value $AlertContent
}

# Generate Daily Report
function New-DailyReport {
    $ReportDate = Get-Date -Format "yyyy-MM-dd"
    $ReportFile = "reports/daily-report-$ReportDate.md"
    
    $Uptime = (Get-Date) - $StartTime
    $TotalHours = [math]::Round($Uptime.TotalHours, 2)
    
    # Get statistics from logs
    $LogContent = Get-Content $LogFile
    $SuccessCount = ($LogContent | Where-Object { $_ -match "\[SUCCESS\]" }).Count
    $ErrorCount = ($LogContent | Where-Object { $_ -match "\[ERROR\]" }).Count
    $WarnCount = ($LogContent | Where-Object { $_ -match "\[WARN\]" }).Count
    
    $Report = @"
# TADAOL v5.0 - Daily Report ($ReportDate)

## System Overview
- **Uptime**: $TotalHours hours
- **Monitor Started**: $StartTime
- **Report Generated**: $(Get-Date)

## Statistics
- **Successful Checks**: $SuccessCount
- **Errors**: $ErrorCount
- **Warnings**: $WarnCount
- **Success Rate**: $([math]::Round(($SuccessCount / ($SuccessCount + $ErrorCount)) * 100, 2))%

## System Health Status
- **API Health**: $(if (Test-ApiHealth) { "✅ Healthy" } else { "❌ Unhealthy" })
- **Database Health**: $(if (Test-DatabaseHealth) { "✅ Healthy" } else { "❌ Unhealthy" })
- **System Resources**: $(if (Test-SystemResources) { "✅ Normal" } else { "⚠️ High Usage" })
- **Active Users**: $(Test-ActiveUsers ? "✅ Active" : "⚠️ Low Activity")
- **Telegram Notifications**: $(if (Test-TelegramNotifications) { "✅ Configured" } else { "⚠️ Not Configured" })

## Recommendations
$(if ($ErrorCount -gt 0) { "- Investigate and resolve $ErrorCount errors reported today" } else { "- System running smoothly with no errors" })
$(if ($WarnCount -gt 5) { "- Review $WarnCount warnings for potential issues" } else { "- System performance within normal parameters" })
- Continue monitoring for 24/7 operation

---
*Report generated by TADAOL Advanced Monitor v5.0*
"@
    
    Set-Content -Path $ReportFile -Value $Report
    Write-Log "Daily report generated: $ReportFile" "SUCCESS"
}

# Main Monitoring Loop
function Start-Monitoring {
    Write-Log "=== TADAOL v5.0 Advanced Monitor Started ===" "SUCCESS"
    Write-Log "Monitoring Interval: $IntervalSeconds seconds" "INFO"
    Write-Log "API URL: $ApiUrl" "INFO"
    Write-Log "Log File: $LogFile" "INFO"
    
    $LastDailyReport = Get-Date
    $ConsecutiveFailures = 0
    
    while ($NonStop -or $ConsecutiveFailures -lt 3) {
        try {
            Write-Log "--- Health Check Cycle Started ---" "INFO"
            
            # Run all health checks
            $ApiHealthy = Test-ApiHealth
            $DbHealthy = Test-DatabaseHealth
            $ResourcesHealthy = Test-SystemResources
            $UsersActive = Test-ActiveUsers
            $TelegramEnabled = Test-TelegramNotifications
            $TradingActive = Test-TradingActivity
            
            # Overall health assessment
            $OverallHealthy = $ApiHealthy -and $DbHealthy -and $ResourcesHealthy -and $UsersActive
            
            if ($OverallHealthy) {
                Write-Log "Overall System Health: ✅ HEALTHY" "SUCCESS"
                $ConsecutiveFailures = 0
            } else {
                Write-Log "Overall System Health: ❌ UNHEALTHY" "ERROR"
                $ConsecutiveFailures++
                
                # Attempt automatic healing
                if (-not $ApiHealthy) {
                    Write-Log "Attempting automatic healing for API..." "WARN"
                    Restart-ApiService | Out-Null
                }
                
                if ($ConsecutiveFailures -ge 3) {
                    Send-Alert "System unhealthy for $ConsecutiveFailures consecutive cycles. Manual intervention required." "CRITICAL"
                }
            }
            
            # Check if it's time for daily report
            $Now = Get-Date
            if (($Now - $LastDailyReport).TotalHours -ge 24) {
                New-DailyReport
                $LastDailyReport = $Now
            }
            
            Write-Log "--- Health Check Cycle Completed ---" "INFO"
            Write-Log "Waiting $IntervalSeconds seconds until next check..." "INFO"
            
            Start-Sleep -Seconds $IntervalSeconds
            
        } catch {
            Write-Log "Monitor Error: $($_.Exception.Message)" "ERROR"
            $ConsecutiveFailures++
            Start-Sleep -Seconds 30
        }
    }
    
    if ($ConsecutiveFailures -ge 3) {
        Send-Alert "Monitor stopped due to consecutive failures. System requires immediate attention." "CRITICAL"
    }
    
    Write-Log "=== TADAOL v5.0 Advanced Monitor Stopped ===" "WARN"
}

# Start monitoring
try {
    Start-Monitoring
} catch {
    Write-Log "Fatal Monitor Error: $($_.Exception.Message)" "ERROR"
    exit 1
}
