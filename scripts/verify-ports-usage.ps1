# TADAOL v5.0 - Port Usage Verification Script
# التحقق من المنافذ المستخدمة وحالة الخدمات

param(
    [switch]$Continuous,
    [int]$Interval = 30
)

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = "White"
    )
    Write-Host $Message -ForegroundColor $Color
}

function Get-ProcessInfo {
    param([int]$Port)
    
    try {
        $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
        if ($connection) {
            $process = Get-Process -Id $connection.OwningProcess -ErrorAction SilentlyContinue
            return @{
                Port = $Port
                Status = "IN_USE"
                ProcessName = $process.ProcessName
                ProcessId = $connection.OwningProcess
                Address = $connection.LocalAddress
            }
        } else {
            return @{
                Port = $Port
                Status = "FREE"
                ProcessName = "None"
                ProcessId = 0
                Address = "N/A"
            }
        }
    } catch {
        return @{
            Port = $Port
            Status = "UNKNOWN"
            ProcessName = "Error"
            ProcessId = 0
            Address = "Error"
        }
    }
}

function Test-ServiceHealth {
    param(
        [string]$Name,
        [string]$Url,
        [int]$Timeout = 5000
    )
    
    try {
        $response = Invoke-WebRequest -Uri $Url -TimeoutSec $Timeout -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            return @{
                Name = $Name
                Url = $Url
                Status = "HEALTHY"
                ResponseTime = $response.Headers.'X-Response-Time'
                StatusCode = $response.StatusCode
            }
        } else {
            return @{
                Name = $Name
                Url = $Url
                Status = "UNHEALTHY"
                ResponseTime = "N/A"
                StatusCode = $response.StatusCode
            }
        }
    } catch {
        return @{
            Name = $Name
            Url = $Url
            Status = "DOWN"
            ResponseTime = "N/A"
            StatusCode = "Error"
        }
    }
}

function Show-SystemStatus {
    Clear-Host
    
    Write-ColorOutput "==========================================================" "Cyan"
    Write-ColorOutput "       TADAOL v5.0 - SYSTEM PORT VERIFICATION" "Yellow"
    Write-ColorOutput "==========================================================" "Cyan"
    Write-ColorOutput ""
    
    Write-ColorOutput "📊 PORT USAGE STATUS:" "Green"
    Write-ColorOutput "----------------------------------------" "Gray"
    
    # التحقق من المنافذ الرئيسية
    $ports = @(3000, 3001, 5173, 7001, 7002, 5432, 6379)
    
    foreach ($port in $ports) {
        $info = Get-ProcessInfo -Port $port
        
        switch ($port) {
            3000 { $serviceName = "Frontend (React)" }
            3001 { $serviceName = "Frontend Dev Server" }
            5173 { $serviceName = "Frontend Vite" }
            7001 { $serviceName = "Backend API (Primary)" }
            7002 { $serviceName = "Backend API (Secondary)" }
            5432 { $serviceName = "PostgreSQL Database" }
            6379 { $serviceName = "Redis Cache" }
            default { $serviceName = "Unknown Service" }
        }
        
        if ($info.Status -eq "IN_USE") {
            Write-ColorOutput "Port $port`: $serviceName" "White"
            Write-ColorOutput "  Status: $($info.Status)" "Green"
            Write-ColorOutput "  Process: $($info.ProcessName) (PID: $($info.ProcessId))" "Gray"
        } else {
            Write-ColorOutput "Port $port`: $serviceName" "White"
            Write-ColorOutput "  Status: $($info.Status)" "Red"
        }
        Write-ColorOutput ""
    }
    
    Write-ColorOutput "🌐 SERVICE HEALTH CHECK:" "Green"
    Write-ColorOutput "----------------------------------------" "Gray"
    
    # التحقق من صحة الخدمات
    $services = @(
        @{ Name = "Backend API"; Url = "http://localhost:7001/health" },
        @{ Name = "Frontend"; Url = "http://localhost:3000" },
        @{ Name = "API Swagger"; Url = "http://localhost:7001/swagger" }
    )
    
    foreach ($service in $services) {
        $health = Test-ServiceHealth -Name $service.Name -Url $service.Url
        
        switch ($health.Status) {
            "HEALTHY" { 
                Write-ColorOutput "$($health.Name): $($health.Status)" "Green"
                Write-ColorOutput "  URL: $($health.Url)" "Gray"
                Write-ColorOutput "  Status Code: $($health.StatusCode)" "Gray"
            }
            "UNHEALTHY" { 
                Write-ColorOutput "$($health.Name): $($health.Status)" "Yellow"
                Write-ColorOutput "  URL: $($health.Url)" "Gray"
                Write-ColorOutput "  Status Code: $($health.StatusCode)" "Gray"
            }
            "DOWN" { 
                Write-ColorOutput "$($health.Name): $($health.Status)" "Red"
                Write-ColorOutput "  URL: $($health.Url)" "Gray"
            }
        }
        Write-ColorOutput ""
    }
    
    Write-ColorOutput "💾 SYSTEM RESOURCES:" "Green"
    Write-ColorOutput "----------------------------------------" "Gray"
    
    $cpu = Get-Counter '\Processor(_Total)\% Processor Time' -ErrorAction SilentlyContinue
    $memory = Get-Counter '\Memory\Available MBytes' -ErrorAction SilentlyContinue
    
    if ($cpu) {
        $cpuUsage = [math]::Round($cpu.CounterSamples.CookedValue, 2)
        Write-ColorOutput "CPU Usage: $cpuUsage%" "White"
    }
    
    if ($memory) {
        $availableMemory = [math]::Round($memory.CounterSamples.CookedValue, 2)
        Write-ColorOutput "Available Memory: $availableMemory MB" "White"
    }
    
    Write-ColorOutput ""
    Write-ColorOutput "🎮 TADAOL STATUS SUMMARY:" "Yellow"
    Write-ColorOutput "----------------------------------------" "Gray"
    
    # التحقق من الحالة العامة
    $frontend = Get-ProcessInfo -Port 3000
    $backend = Get-ProcessInfo -Port 7001
    $backendHealth = Test-ServiceHealth -Name "Backend API" -Url "http://localhost:7001/health"
    
    if ($frontend.Status -eq "IN_USE" -and $backend.Status -eq "IN_USE" -and $backendHealth.Status -eq "HEALTHY") {
        Write-ColorOutput "🎉 TADAOL v5.0: FULLY OPERATIONAL" "Green"
        Write-ColorOutput "   ✅ Frontend: Running on Port 3000" "Green"
        Write-ColorOutput "   ✅ Backend: Running on Port 7001" "Green"
        Write-ColorOutput "   ✅ API Health: $($backendHealth.Status)" "Green"
        Write-ColorOutput "   🌐 Access: http://localhost:3000" "Cyan"
        Write-ColorOutput "   📚 API Docs: http://localhost:7001/swagger" "Cyan"
    } else {
        Write-ColorOutput "⚠️  TADAOL v5.0: PARTIALLY OPERATIONAL" "Yellow"
        if ($frontend.Status -ne "IN_USE") {
            Write-ColorOutput "   ❌ Frontend: Not running on Port 3000" "Red"
        } else {
            Write-ColorOutput "   ✅ Frontend: Running on Port 3000" "Green"
        }
        
        if ($backend.Status -ne "IN_USE") {
            Write-ColorOutput "   ❌ Backend: Not running on Port 7001" "Red"
        } else {
            Write-ColorOutput "   ✅ Backend: Running on Port 7001" "Green"
        }
        
        if ($backendHealth.Status -ne "HEALTHY") {
            Write-ColorOutput "   ❌ API Health: $($backendHealth.Status)" "Red"
        } else {
            Write-ColorOutput "   ✅ API Health: $($backendHealth.Status)" "Green"
        }
    }
    
    Write-ColorOutput ""
    Write-ColorOutput "==========================================================" "Cyan"
    Write-ColorOutput "Last Updated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')" "Gray"
    Write-ColorOutput "==========================================================" "Cyan"
}

# التشغيل الرئيسي
if ($Continuous) {
    Write-ColorOutput "Starting continuous monitoring... (Press Ctrl+C to stop)" "Yellow"
    while ($true) {
        Show-SystemStatus
        Start-Sleep -Seconds $Interval
        Clear-Host
    }
} else {
    Show-SystemStatus
}

Write-ColorOutput ""
Write-ColorOutput "Press any key to continue..." "Gray"
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
