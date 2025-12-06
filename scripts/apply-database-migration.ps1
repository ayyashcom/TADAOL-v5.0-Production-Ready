# Apply TADAOL Database Migration
# This script applies the complete domain schema migration to PostgreSQL

param(
    [string]$DbHost = "localhost",
    [int]$Port = 5432,
    [string]$Database = "tadaol_db",
    [string]$User = "postgres",
    [string]$Password = "12345"
)

Write-Host "🔄 بدء تطبيق هجرة قاعدة البيانات TADAOL..." -ForegroundColor Green
Write-Host "📍 الاتصال بقاعدة البيانات: $DbHost`:$Port`/$Database" -ForegroundColor Yellow

# Set PGPASSWORD environment variable for non-interactive authentication
$env:PGPASSWORD = $Password

try {
    # Check if PostgreSQL is accessible
    Write-Host "🔍 التحقق من الاتصال بقاعدة البيانات..." -ForegroundColor Yellow
    $testResult = psql -h $DbHost -p $Port -U $User -d $Database -c "SELECT version();" -t
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ الاتصال بقاعدة البيانات ناجح" -ForegroundColor Green
        Write-Host "📊 إصدار PostgreSQL: $testResult" -ForegroundColor Cyan
    } else {
        throw "فشل الاتصال بقاعدة البيانات"
    }

    # Apply migration
    Write-Host "🚀 تطبيق ملف الهجرة apply-migration.sql..." -ForegroundColor Yellow
    $migrationResult = psql -h $DbHost -p $Port -U $User -d $Database -f "apply-migration.sql"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ تم تطبيق الهجرة بنجاح!" -ForegroundColor Green
        Write-Host "📋 النتيجة: $migrationResult" -ForegroundColor Cyan
    } else {
        throw "فشل تطبيق الهجرة"
    }

    # Verify tables were created
    Write-Host "🔍 التحقق من إنشاء الجداول..." -ForegroundColor Yellow
    $tablesResult = psql -h $DbHost -p $Port -U $User -d $Database -c "
        SELECT table_name 
        FROM information_schema.tables 
        WHERE table_schema = 'public' 
        ORDER BY table_name;" -t
    
    if ($LASTEXITCODE -eq 0) {
        $tables = $tablesResult -split "`n" | Where-Object { $_.Trim() -ne "" }
        Write-Host "✅ تم العثور على $($tables.Count) جدول:" -ForegroundColor Green
        $tables | ForEach-Object { Write-Host "   📁 $($_.Trim())" -ForegroundColor Cyan }
    }

    # Verify basic data was inserted
    Write-Host "🔍 التحقق من البيانات الأساسية..." -ForegroundColor Yellow
    $tenantsCount = psql -h $DbHost -p $Port -U $User -d $Database -c "SELECT COUNT(*) FROM ""Tenants"";" -t
    $tradingLevelsCount = psql -h $DbHost -p $Port -U $User -d $Database -c "SELECT COUNT(*) FROM ""TradingLevels"";" -t
    $systemDefaultsCount = psql -h $DbHost -p $Port -U $User -d $Database -c "SELECT COUNT(*) FROM ""SystemDefaults"";" -t
    
    Write-Host "📊 البيانات الأساسية:" -ForegroundColor Green
    Write-Host "   🏢 Tenants: $tenantsCount" -ForegroundColor Cyan
    Write-Host "   📈 Trading Levels: $tradingLevelsCount" -ForegroundColor Cyan
    Write-Host "   ⚙️ System Defaults: $systemDefaultsCount" -ForegroundColor Cyan

    # Final verification
    Write-Host "🎯 التحقق النهائي من تكامل قاعدة البيانات..." -ForegroundColor Yellow
    $integrityCheck = psql -h $DbHost -p $Port -U $User -d $Database -c "
        SELECT 
            COUNT(*) as total_tables,
            COUNT(CASE WHEN table_name LIKE '%User%' OR table_name LIKE '%Account%' OR table_name LIKE '%Tenant%' THEN 1 END) as core_tables
        FROM information_schema.tables 
        WHERE table_schema = 'public';" -t
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ فحص التكامل مكتمل!" -ForegroundColor Green
        Write-Host "📊 الإحصائيات: $integrityCheck" -ForegroundColor Cyan
    }

    Write-Host "🎉 قاعدة بيانات TADAOL جاهزة للاستخدام!" -ForegroundColor Green
    Write-Host "🔗 Connection String: postgresql+asyncpg://postgres:12345@localhost:5432/tadaol_db" -ForegroundColor Yellow

} catch {
    Write-Host "❌ حدث خطأ: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "📋 التفاصيل: $($_.Exception.ToString())" -ForegroundColor Red
    exit 1
} finally {
    # Clear password environment variable
    Remove-Item Env:PGPASSWORD -ErrorAction SilentlyContinue
}

Write-Host "✅ انتهت عملية الهجرة بنجاح" -ForegroundColor Green
