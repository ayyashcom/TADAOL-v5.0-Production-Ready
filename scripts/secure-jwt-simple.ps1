# سكربت بسيط لتأمين المفتاح السري (JWT Secret)
# إنشاء وتعيين مفتاح JWT عشوائي طوله 33 حرف

Write-Host "🔒 بدء مهمة تأمين المفتاح السري (JWT Secret)" -ForegroundColor Green

# إنشاء مفتاح JWT عشوائي
$characters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*"
$random = New-Object System.Random
$jwtSecret = -join (1..33 | ForEach-Object { $characters[$random.Next(0, $characters.Length)] })

Write-Host "✅ تم إنشاء مفتاح JWT عشوائي طوله 33 حرف" -ForegroundColor Green
Write-Host "🔐 المفتاح: $jwtSecret" -ForegroundColor Cyan

# حفظ المفتاح في ملف مؤقت
$tempFile = "temp-jwt-secret.txt"
$jwtSecret | Out-File -FilePath $tempFile -Encoding UTF8
Write-Host "💾 تم حفظ المفتاح المؤقت في: $tempFile" -ForegroundColor Yellow

# إضافة قسم JWT إلى appsettings.json إذا لم يكن موجوداً
$appSettingsPath = "src/Tadaol.API/appsettings.json"
$appSettings = Get-Content $appSettingsPath | ConvertFrom-Json

# إضافة قسم JWT إذا لم يكن موجوداً
if (-not $appSettings.Jwt) {
    $appSettings | Add-Member -Type NoteProperty -Name "Jwt" -Value @{}
}

# إضافة المفتاح إلى قسم JWT
$appSettings.Jwt | Add-Member -Type NoteProperty -Name "Secret" -Value "PLACEHOLDER_USE_SECRET_MANAGER" -Force

# حفظ appsettings.json المحدث
$appSettings | ConvertTo-Json -Depth 10 | Set-Content $appSettingsPath
Write-Host "✅ تم تحديث appsettings.json مع عنصر نائب للمفتاح" -ForegroundColor Green

# إنشاء تقرير بسيط
$reportContent = @"
# تقرير تأمين المفتاح السري (JWT Secret)

## 📋 تفاصيل التنفيذ

**التاريخ والوقت:** $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss UTC')
**المشروع:** TADAOL v5.0
**المهمة:** تأمين المفتاح السري JWT Secret

## 🔐 المفتاح العشوائي الذي تم إنشاؤه

**المفتاح:** $jwtSecret
**الطول:** 33 حرف
**يحتوي على:** أحرف كبيرة، أحرف صغيرة، أرقام، رموز خاصة

## ✅ الخطوات المنفذة

1. ✅ إنشاء مفتاح JWT عشوائي (33 حرف)
2. ✅ إضافة قسم Jwt إلى appsettings.json
3. ✅ وضع عنصر نائب "PLACEHOLDER_USE_SECRET_MANAGER"
4. 📋 المفتاح الفعلي محفوظ في ملف: $tempFile

## 🔄 الخطوات التالية المطلوبة يدوياً

### 1. تهيئة Secret Manager
```powershell
cd src/Tadaol.API
dotnet user-secrets init
```

### 2. تعيين المفتاح السري
```powershell
dotnet user-secrets set "Jwt:Secret" "$jwtSecret"
```

### 3. التحقق من المفتاح
```powershell
dotnet user-secrets get "Jwt:Secret"
```

## 🔐 معلومات الأمان

**الحالة:** المفتاح جاهز للتخزين الآمن
**appsettings.json:** يحتوي على عنصر نائب فقط
**التوصية:** استخدم Secret Manager لتخزين المفتاح الفعلي

---

*تم إنشاء هذا التقرير تلقائياً*
"@

# حفظ التقرير
$reportPath = "reports/jwt-secret-generated-$(Get-Date -Format 'yyyyMMdd-HHmmss').md"
$reportContent | Out-File -FilePath $reportPath -Encoding UTF8

Write-Host "✅ تم حفظ التقرير: $reportPath" -ForegroundColor Green
Write-Host "🎉 تم إنشاء المفتاح العشوائي بنجاح!" -ForegroundColor Green
Write-Host "📋 الملفات المعدلة:" -ForegroundColor Cyan
Write-Host "   - $appSettingsPath (إضافة قسم JWT)" -ForegroundColor White
Write-Host "   - $tempFile (المفتاح العشوائي)" -ForegroundColor White
Write-Host "   - $reportPath (تقرير التنفيذ)" -ForegroundColor White
Write-Host "" -ForegroundColor White
Write-Host "🔄 الخطوات التالية:" -ForegroundColor Yellow
Write-Host "1. cd src/Tadaol.API" -ForegroundColor White
Write-Host "2. dotnet user-secrets init" -ForegroundColor White
Write-Host "3. dotnet user-secrets set `"Jwt:Secret`" `"$jwtSecret`"" -ForegroundColor White
