# PowerShell Script لتطبيق الهجرة مباشرة على قاعدة البيانات
# TADAOL v5.0 - Database Migration Script

Write-Host "🔄 بدء تطبيق هجرة قاعدة بيانات TADAOL v5.0..." -ForegroundColor Cyan

# تحقق من وجود Docker
try {
    $dockerCheck = docker --version
    Write-Host "✅ Docker متاح: $dockerCheck" -ForegroundColor Green
} catch {
    Write-Host "❌ Docker غير متاح. الرجاء تثبيت Docker أولاً." -ForegroundColor Red
    exit 1
}

# تحقق من وجود container
try {
    $containerCheck = docker ps --filter "name=postgres" --format "table {{.Names}}"
    if ($containerCheck -like "*postgres*") {
        Write-Host "✅ PostgreSQL container يعمل" -ForegroundColor Green
        $containerName = "postgres"
    } else {
        $containerCheck = docker ps --filter "name=tadaol-db" --format "table {{.Names}}"
        if ($containerCheck -like "*tadaol-db*") {
            Write-Host "✅ TADAOL DB container يعمل" -ForegroundColor Green
            $containerName = "tadaol-db"
        } else {
            Write-Host "❌ لم يتم العثور على PostgreSQL container" -ForegroundColor Red
            Write-Host "الـ containers المتاحة:" -ForegroundColor Yellow
            docker ps
            exit 1
        }
    }
} catch {
    Write-Host "❌ خطأ في التحقق من containers" -ForegroundColor Red
    exit 1
}

Write-Host "📂 استخدام container: $containerName" -ForegroundColor Yellow

# تحقق من وجود ملف الهجرة
$migrationFile = "apply-migration.sql"
if (Test-Path $migrationFile) {
    Write-Host "✅ ملف الهجرة موجود: $migrationFile" -ForegroundColor Green
} else {
    Write-Host "❌ ملف الهجرة غير موجود: $migrationFile" -ForegroundColor Red
    exit 1
}

# تطبيق الهجرة
try {
    Write-Host "🔄 جاري تطبيق الهجرة..." -ForegroundColor Cyan
    $result = Get-Content $migrationFile | docker exec -i $containerName psql -U postgres -d tadaol_db
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ تم تطبيق الهجرة بنجاح!" -ForegroundColor Green
        
        # التحقق من الجداول بعد الهجرة
        Write-Host "🔍 التحقق من الجداول بعد الهجرة..." -ForegroundColor Cyan
        $tables = docker exec $containerName psql -U postgres -d tadaol_db -c "SELECT table_name FROM information_schema.tables WHERE table_schema = 'public' ORDER BY table_name;"
        Write-Host "📊 الجداول الموجودة:" -ForegroundColor Yellow
        $tables
        Write-Host ""
        Write-Host "📈 إجمالي عدد الجداول: $($tables.Count)" -ForegroundColor Green
        
    } else {
        Write-Host "❌ فشل تطبيق الهجرة" -ForegroundColor Red
        Write-Host "كود الخروج: $LASTEXITCODE" -ForegroundColor Red
        exit $LASTEXITCODE
    }
} catch {
    Write-Host "❌ خطأ أثناء تطبيق الهجرة: $_" -ForegroundColor Red
    exit 1
}

Write-Host "🎉 اكتملت عملية الهجرة بنجاح!" -ForegroundColor Green
Write-Host "📋 قاعدة بيانات TADAOL v5.0 جاهزة للتشغيل الكامل" -ForegroundColor Cyan

# عرض الـ Connection String للتحقق
Write-Host ""
Write-Host "🔗 Connection String:" -ForegroundColor Yellow
Write-Host "postgresql+asyncpg://postgres:12345@localhost:5432/tadaol_db" -ForegroundColor White

Write-Host ""
Write-Host "🚀 يمكن الآن تشغيل التطبيق الكامل!" -ForegroundColor Green
