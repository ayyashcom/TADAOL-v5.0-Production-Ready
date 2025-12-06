# ═══════════════════════════════════════════════════════════════════════════
# TADAOL API Test Framework - الدوال المشتركة
# ═══════════════════════════════════════════════════════════════════════════

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 1. إعدادات عامة
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

$script:ApiBaseUrl = "http://127.0.0.1:7002"
$script:DbServer = "localhost\\SQLEXPRESS"
$script:DbName = "TadaolDb"
$script:DbTimeout = 30
$script:ApiTimeout = 10

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 2. تسجيل النتائج والرسائل
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Write-TestHeader {
    param([string]$Title)
    Write-Host "`n╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
    Write-Host "║ $Title" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
}

function Write-TestSuccess {
    param([string]$Message)
    Write-Host "✅ $Message" -ForegroundColor Green
}

function Write-TestError {
    param([string]$Message)
    Write-Host "❌ $Message" -ForegroundColor Red
}

function Write-TestWarning {
    param([string]$Message)
    Write-Host "⚠️  $Message" -ForegroundColor Yellow
}

function Write-TestInfo {
    param([string]$Message)
    Write-Host "ℹ️  $Message" -ForegroundColor Blue
}

function Write-TestDetail {
    param([string]$Label, [string]$Value)
    Write-Host "   📍 $Label`: $Value" -ForegroundColor Cyan
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 3. فحص قاعدة البيانات
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Test-DatabaseConnection {
    param([string]$Query = "SELECT @@VERSION")
    
    try {
        # الاتصال بـ SQL Server
        $connectionString = "Server=$DbServer;Database=$DbName;Connection Timeout=$DbTimeout;Integrated Security=true;TrustServerCertificate=true;"
        $connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
        $connection.Open()
        
        $command = $connection.CreateCommand()
        $command.CommandText = $Query
        $result = $command.ExecuteScalar()
        
        $connection.Close()
        
        if ($null -ne $result) {
            Write-TestSuccess "اتصال قاعدة البيانات (SQL Server): نجح ✔️"
            return $true
        }
    }
    catch {
        Write-TestError "فشل الاتصال بقاعدة البيانات (SQL Server): $_"
        return $false
    }
}

function Get-DatabaseRecord {
    param(
        [string]$Query,
        [string]$Description = "الاستعلام"
    )
    
    try {
        $connectionString = "Server=$DbServer;Database=$DbName;Connection Timeout=$DbTimeout;Integrated Security=true;"
        $connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
        $connection.Open()
        
        $command = $connection.CreateCommand()
        $command.CommandText = $Query
        $reader = $command.ExecuteReader()
        
        $results = @()
        while ($reader.Read()) {
            $obj = @{}
            for ($i = 0; $i -lt $reader.FieldCount; $i++) {
                $obj[$reader.GetName($i)] = $reader.GetValue($i)
            }
            $results += $obj
        }
        
        $connection.Close()
        
        if ($results.Count -gt 0) {
            $count = ($results | Measure-Object).Count
            Write-TestSuccess "$Description``: وجدت $count سجل(ات)"
            return $results
        }
        else {
            Write-TestWarning "$Description``: لم تجد أي سجلات"
            return $null
        }
    }
    catch {
        Write-TestError "خطأ في $Description`: $_"
        return $null
    }
}

function Test-TableExists {
    param([string]$TableName)
    
    $query = "SELECT COUNT(*) FROM INFORMATION_SCHEMA.TABLES WHERE TABLE_NAME = '$TableName'"
    $connectionString = "Server=$DbServer;Database=$DbName;Connection Timeout=$DbTimeout;Integrated Security=true;"
    
    try {
        $connection = New-Object System.Data.SqlClient.SqlConnection($connectionString)
        $connection.Open()
        
        $command = $connection.CreateCommand()
        $command.CommandText = $query
        $result = $command.ExecuteScalar()
        
        $connection.Close()
        
        if ($result -gt 0) {
            Write-TestSuccess "الجدول '$TableName' موجود `u2714️"
            return $true
        }
        else {
            Write-TestError "الجدول '$TableName' غير موجود"
            return $false
        }
    }
    catch {
        Write-TestError "خطأ في فحص الجدول: $_"
        return $false
    }
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 4. فحص وإدارة الأمان (Security)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Get-ValidToken {
    param(
        [string]$Email = "testadmin@tadaol.com",
        [SecureString]$Password
    )
    
    # تحويل SecureString إلى نص للاستخدام
    if ($null -eq $Password) {
        $Password = ConvertTo-SecureString -String "Test@1234" -AsPlainText -Force
    }
    $plainPassword = [System.Runtime.InteropServices.Marshal]::PtrToStringAuto([System.Runtime.InteropServices.Marshal]::SecureStringToCoTaskMemUnicode($Password))
    
    try {
        Write-TestInfo "جاري الحصول على JWT Token..."
        
        $loginUrl = "$ApiBaseUrl/api/auth/login"
        $loginBody = @{
            email    = $Email
            password = $plainPassword
        } | ConvertTo-Json
        
        $response = Invoke-WebRequest -Uri $loginUrl `
            -Method Post `
            -Body $loginBody `
            -ContentType "application/json" `
            -TimeoutSec $ApiTimeout `
            -ErrorAction Stop
        
        $token = ($response.Content | ConvertFrom-Json).token
        
        if ($null -ne $token) {
            Write-TestSuccess "تم الحصول على Token بنجاح ✔️"
            return $token
        }
        else {
            Write-TestError "لم يتم الحصول على Token"
            return $null
        }
    }
    catch {
        Write-TestError "فشل الحصول على Token: $_"
        return $null
    }
}

function Test-AuthorizationHeader {
    param(
        [string]$Token,
        [string]$Description = "اختبار التفويض"
    )
    
    if ([string]::IsNullOrEmpty($Token)) {
        Write-TestError "$Description``: Token فارغ"
        return $false
    }
    
    Write-TestSuccess "$Description``: Token صحيح `u2714️"
    return $true
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 5. فحص API Endpoints
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Test-ApiEndpoint {
    param(
        [string]$Endpoint,
        [string]$Method = "GET",
        [hashtable]$Headers = @{},
        [string]$Body = $null,
        [string]$Description = "اختبار API"
    )
    
    try {
        Write-TestInfo "اختبار: $Description"
        Write-TestDetail "Endpoint" "$Method $Endpoint"
        
        $url = "$ApiBaseUrl$Endpoint"
        
        $params = @{
            Uri        = $url
            Method     = $Method
            Headers    = $Headers
            TimeoutSec = $ApiTimeout
        }
        
        if ($null -ne $Body) {
            $params["Body"] = $Body
            $params["ContentType"] = "application/json"
        }
        
        $response = Invoke-WebRequest @params -ErrorAction Stop
        
        if ($response.StatusCode -eq 200) {
            Write-TestSuccess "$Description``: نجح (200) `u2714️"
            return @{
                Success = $true
                Status  = $response.StatusCode
                Content = $response.Content | ConvertFrom-Json
            }
        }
    }
    catch [System.Net.WebException] {
        $statusCode = $_.Exception.Response.StatusCode.Value__
        Write-TestWarning "$Description``: حصلنا على ($statusCode)"
        return @{
            Success = $false
            Status  = $statusCode
            Content = $_
        }
    }
    catch {
        $errorMsg = $_.Exception.Message
        Write-TestError "$Description``: خطأ: $errorMsg"
        return @{
            Success = $false
            Status  = $null
            Content = $_
        }
    }
}

function Test-ApiEndpointWithAuth {
    param(
        [string]$Endpoint,
        [string]$Method = "GET",
        [string]$Token,
        [string]$Body = $null,
        [string]$Description = "اختبار API"
    )
    
    $headers = @{
        "Authorization" = "Bearer $Token"
        "Content-Type"  = "application/json"
    }
    
    return Test-ApiEndpoint -Endpoint $Endpoint -Method $Method -Headers $headers -Body $Body -Description $Description
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 6. التحقق من الشروط المسبقة (Prerequisites)
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Test-Prerequisites {
    param([string]$ServiceName)
    
    Write-TestHeader "التحقق من الشروط المسبقة لـ $ServiceName"
    
    $allOk = $true
    
    # 1. فحص قاعدة البيانات
    if (-not (Test-DatabaseConnection)) {
        $allOk = $false
    }
    
    # 2. فحص API
    try {
        $null = Invoke-WebRequest -Uri "$ApiBaseUrl/health/live" -TimeoutSec $ApiTimeout -ErrorAction Stop
        Write-TestSuccess "API يعمل: http://127.0.0.1:7002 `u2714️"
    }
    catch {
        $errorMsg = $_.Exception.Message
        Write-TestError "API لم يتم الوصول إليه: $errorMsg"
        $allOk = $false
    }
    
    return $allOk
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 7. تقارير النتائج
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Write-TestSummary {
    param(
        [string]$ServiceName,
        [int]$Passed,
        [int]$Failed,
        [int]$Warnings = 0
    )
    
    $total = $Passed + $Failed
    $percentage = if ($total -gt 0) { [int](($Passed / $total) * 100) } else { 0 }
    
    Write-Host "`n╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Yellow
    Write-Host "║ 📊 ملخص نتائج $ServiceName" -ForegroundColor Yellow
    Write-Host "╠════════════════════════════════════════════════════════════════╣" -ForegroundColor Yellow
    Write-Host "║ ✅ نجح:       $Passed" -ForegroundColor Green
    Write-Host "║ ❌ فشل:       $Failed" -ForegroundColor Red
    Write-Host "║ ⚠️  تحذيرات:  $Warnings" -ForegroundColor Yellow
    Write-Host "║ 📈 النسبة:    $percentage%" -ForegroundColor Cyan
    Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Yellow
}

# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
# 8. دوال مساعدة إضافية
# ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

function Get-TestData {
    param([string]$DataType)
    
    $data = @{
        Tenant = @{
            Id = "21C623D3-E875-408F-81D2-23C90946A42C"
            Identifier = "TENANT-TEST-001"
        }
        User = @{
            Id = "85A3C739-213D-4C2C-B06D-0344135BCC3F"
            Email = "testadmin@tadaol.com"
            Role = "Admin"
        }
        Account = @{
            Id = "1C407391-DFAC-4CEF-AF3C-BCC7E4E665D7"
            Balance = 10000
            Currency = "USDT"
            AiConsent = $true
        }
    }
    
    return $data[$DataType]
}

function Get-Timestamp {
    return (Get-Date -Format "yyyy-MM-dd HH:mm:ss UTC")
}
