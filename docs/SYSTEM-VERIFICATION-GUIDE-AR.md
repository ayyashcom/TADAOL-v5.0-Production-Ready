# 📊 دليل التحقق من عمل النظام ومراقبة السجلات

## 🎯 **مقدمة**

بعد تشغيل `start-development.bat` بنجاح، هذا الدليل يوضح كيف تتأكد من أن جميع خدمات TADAOL تعمل بشكل صحيح وكيف تراقب السجلات لتشخيص أي مشاكل.

---

## 🔍 **1. التحقق من عمل الخدمات**

### 🟢 **التحقق السريع (دقيقة واحدة)**

افتح المتصفح على هذه الروابط للتأكد من عمل الخدمات:

#### **الخلفية (Backend)**
```
🌐 Health Check:          https://localhost:7001/health
📚 Swagger Documentation: https://localhost:7001/swagger
🔐 API Info:             https://localhost:7001/api/info
```

#### **الواجهة الأمامية (Frontend)**
```
🎨 Frontend App:         http://localhost:3000
📱 Responsive Test:      http://localhost:3000 (حجم مختلف)
```

#### **النتائج المتوقعة:**
- ✅ Health Check: `{"status":"healthy","timestamp":"..."}`
- ✅ Swagger: صفحة التوثيق تعمل
- ✅ Frontend: صفحة TADAOL Trading Dashboard تظهر

---

## 📊 **2. التحقق من السجلات (Logs)**

### 🗂️ **أماكن السجلات**

#### **الخلفية (Backend Logs)**
```
📁 المجلد:              src/Tadaol.API/logs/
📄 الملفات:
   - log-2025-11-22.txt          (سجلات اليوم)
   - error-2025-11-22.txt        (الأخطاء فقط)
   - performance-2025-11-22.txt  (الأداء)
```

#### **الواجهة الأمامية (Frontend Logs)**
```
🌐 المتصفح:            F12 → Console Tab
📊 Network:           F12 → Network Tab
📱 Errors:            F12 → Console (أحمر)
```

#### **Docker Logs**
```bash
# عرض سجلات所有 الحاويات
docker-compose logs -f

# سجلات الخلفية فقط
docker-compose logs -f tadaol-api

# سجلات الواجهة فقط
docker-compose logs -f tadaol-frontend

# سجلات قاعدة البيانات
docker-compose logs -f postgres
```

---

## 🔧 **3. التحقق من قاعدة البيانات**

### 🗄️ **الاتصال بقاعدة البيانات**

#### **باستخدام pgAdmin**
```
🔗 Host:        localhost
🔌 Port:        5432
👤 Username:    postgres
🔐 Password:    12345
📊 Database:    tadaol_db
```

#### **باستخدام سطر الأوامر**
```bash
# الدخول إلى حاوية PostgreSQL
docker-compose exec postgres psql -U postgres -d tadaol_db

# التحقق من الجداول
\dt

# التحقق من البيانات
SELECT COUNT(*) FROM "Accounts";
SELECT COUNT(*) FROM "Orders";
SELECT COUNT(*) FROM "Users";
```

---

## 🌐 **4. اختبار API Endpoints**

### 📡 **اختبار باستخدام Swagger**

1. افتح: https://localhost:7001/swagger
2. جرب هذه الـ endpoints:

#### **Health & Info**
```
GET /health                    - التحقق من صحة الخدمة
GET /api/info                  - معلومات النظام
GET /weatherforecast           - بيانات تجريبية
```

#### **Authentication**
```
POST /v1.0/auth/login         - تسجيل الدخول
POST /v1.0/auth/register      - إنشاء حساب جديد
GET  /v1.0/auth/profile      - معلومات المستخدم
```

#### **Trading**
```
GET  /api/trading/orders       - عرض所有 الطلبات
POST /api/trading/create-order - إنشاء طلب جديد
GET  /api/trading/portfolio    - عرض المحفظة
```

### 🧪 **اختبار باستخدام curl**

```bash
# Health Check
curl -k https://localhost:7001/health

# Login (استبدل بالمعلومات الصحيحة)
curl -k -X POST https://localhost:7001/v1.0/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password123"}'

# Get Orders (مع token)
curl -k -H "Authorization: Bearer YOUR_TOKEN" \
  https://localhost:7001/api/trading/orders
```

---

## 🔗 **5. التحقق من WebSocket Connection**

### 📡 **اختبار WebSocket**

#### **باستخدام المتصفح**
```javascript
// افتح Console في المتصفح (F12)
const ws = new WebSocket('wss://localhost:7001/tradingHub');

ws.onopen = () => console.log('✅ WebSocket Connected');
ws.onmessage = (e) => console.log('📨 Message:', e.data);
ws.onerror = (e) => console.log('❌ Error:', e);
ws.onclose = () => console.log('🔌 Disconnected');
```

#### **التحقق من SignalR**
1. افتح: https://localhost:7001/swagger
2. ابحث عن TradingHub endpoints
3. جرب الإتصال من خلال الواجهة الأمامية

---

## 📈 **6. مراقبة الأداء**

### 🚀 **Performance Metrics**

#### **Backend Performance**
```
📊 أوقات الاستجابة:      <100ms (هدف)
💾 استخدام الذاكرة:       <500MB
🖥️  استخدام المعالج:        <70%
📡 عدد الطلبات/ثانية:     1000+ (هدف)
```

#### **Frontend Performance**
```
⚡ وقت التحميل الأول:     <3 ثوانٍ
🔄 Interactive Time:      <5 ثوانٍ
📱 Mobile Performance:    >90 نقطة
💾 Bundle Size:          <1MB
```

### 📊 **مراقبة مباشرة**

#### **باستخدام Performance Monitor**
```bash
# تشغيل مراقبة الأداء
dotnet-counters monitor --name Tadaol.API

# مراقبة الذاكرة
dotnet-trace collect -p PID --providers Microsoft-Windows-DotNETRuntime
```

---

## 🚨 **7. تشخيص المشاكل الشائعة**

### ❌ **المشاكل والحلول**

#### **مشكلة: الخلفية لا تعمل**
```
🔍 الأعراض:
   - localhost:7001 لا يستجيب
   - Connection refused

🛠️ الحلول:
   1. تحقق من عملية .NET: tasklist | findstr dotnet
   2. أعد تشغيل: cd src/Tadaol.API && dotnet run
   3. تحقق من المنفذ: netstat -an | findstr 7001
   4. تحقق من SSL Certificate: dotnet dev-certs https --trust
```

#### **مشكلة: الواجهة الأمامية لا تعمل**
```
🔍 الأعراض:
   - localhost:3000 لا يستجيب
   - Cannot GET /

🛠️ الحلول:
   1. أدخل مجلد Frontend: cd TadaolFrontend
   2. تثبيت الاعتماديات: npm install
   3. إعادة التشغيل: npm start
   4. تحقق من Proxy: package.json proxy setting
```

#### **مشكلة: قاعدة البيانات لا تتصل**
```
🔍 الأعراض:
   - Connection timeout
   - Invalid connection string

🛠️ الحلول:
   1. تحقق Docker: docker ps | findstr postgres
   2. تحقق الاتصال: telnet localhost 5432
   3. أعد تشغيل: docker-compose restart postgres
   4. تحقق من البيانات: .env file
```

#### **مشكلة: WebSocket لا يعمل**
```
🔍 الأعراض:
   - WebSocket connection failed
   - SignalR errors

🛠️ الحلول:
   1. تحقق من HTTPS: يجب استخدام https://
   2. تحقق من Certificate: SSL certificate صالح
   3. تحقق من Firewall: المنفذ 7001 مفتوح
   4. تحقق من Browser Console لأخطاء JavaScript
```

---

## 📋 **8. قائمة التحقق اليومية**

### ✅ **فحص سريع (5 دقائق)**

```
🌐 Backend Health:       [ ] curl -k https://localhost:7001/health
🎨 Frontend Load:        [ ] http://localhost:3000
📊 Swagger Access:        [ ] https://localhost:7001/swagger
🗄️ Database Connection:   [ ] docker-compose logs postgres
📡 WebSocket Test:       [ ] Test connection in browser
📊 Error Logs:           [ ] Check for red errors
```

### ✅ **فحص شامل (15 دقيقة)**

```
🔐 Authentication Test:   [ ] Login/Register flow
📈 Trading Endpoints:     [ ] Create/Get orders
🌐 API Performance:       [ ] Response times <100ms
💾 Memory Usage:          [ ] <500MB per service
📊 Database Tables:       [ ] All tables exist
🔗 WebSocket Events:      [ ] Real-time updates work
📱 Mobile Responsive:     [ ] Test on different sizes
```

---

## 📊 **9. توليد تقارير الحالة**

### 📈 **تقرير آلي**

```bash
# تشغيل فحص شامل
scripts/auto-verify-system.bat

# التقرير يظهر:
✅ Backend Status: Healthy (Response: 45ms)
✅ Frontend Status: Running (Port: 3000)
✅ Database Status: Connected (15 tables)
✅ WebSocket Status: Connected
✅ SSL Certificate: Valid
✅ Memory Usage: 245MB/500MB
✅ Error Rate: 0.1%
```

### 📋 **تقرير مفصل**

```bash
# إنشاء تقرير كامل
scripts/generate-status-report.sh

# يحتوي على:
📊 Performance Metrics
🔍 Security Check
💾 Database Analysis
🌐 API Documentation Status
📱 Frontend Analysis
🚨 Error Summary
```

---

## 🆘 **10. الحصول على المساعدة**

### 📞 **متى تطلب المساعدة**

```
🚨 الحالات الطارئة:
   - الخدمات لا تعمل تماماً
   - فقدان البيانات
   - مشاكل أمنية

📝 الحالات العادية:
   - أسئلة عن الأداء
   - طلبات تحسين
   - مشاكل في التكوين
```

### 📧 **طرق التواصل**

```
📧 البريد الإلكتروني:   dev-team@tadaol.com
💬 GitHub Issues:       https://github.com/ayyashcom/tadaol-platform/issues
📋 GitHub Discussions:  https://github.com/ayyashcom/tadaol-platform/discussions
📞 الطوارئ:           https://github.com/ayyashcom/tadaol-platform/issues/new?assignees=&labels=bug%2Curgent&template=bug_report.md
```

---

## 🎯 **الخلاصة**

### ✅ **النظام يعمل بشكل صحيح إذا:**

```
🌐 جميع الـ URLs تستجيب
📊 لا توجد أخطاء حمراء في Console
🗄️ قاعدة البيانات متصلة والجداول موجودة
📡 WebSocket يتصل ويستقبل رسائل
📊 Performance Metrics في النطاق المحدد
📱 الواجهة تعمل على جميع أحجام الشاشات
🔐 Authentication يعمل بشكل صحيح
```

### 🚨 **اطلب المساعدة إذا:**

```
❌ أي خدمة لا تعمل بعد 5 دقائق من بدء التشغيل
❌ تظهر أخطاء حمراء كثيرة في Console
❌ قاعدة البيانات لا تتصل
❌ الأداء بطيء جداً (>5 ثوانٍ للاستجابة)
❌ فقدت بيانات أو إعدادات
```

---

## 📚 **روابط مفيدة**

```
📖 التوثيق الكامل:       docs/DOCUMENTATION-COMPLETE.md
🔧 دليل المطورين:       docs/DEVELOPMENT-COMPLETE-SETUP.md
🐛 الإبلاغ عن مشاكل:    https://github.com/ayyashcom/tadaol-platform/issues
💬 النقاشات:           https://github.com/ayyashcom/tadaol-platform/discussions
📊 Performance Guide:   docs/PERFORMANCE-OPTIMIZATION-GUIDE.md
🔒 Security Guide:      docs/SECURITY-BEST-PRACTICES.md
```

---

**🎉 نظام TADAOL الآن جاهز للمراقبة والاستخدام!**

**آخر تحديث: 22 نوفمبر 2025**
