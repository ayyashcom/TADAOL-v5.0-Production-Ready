# 🔌 Swagger/OpenAPI Integration Guide
**دليل استخدام Swagger للتفاعل مع الـ API**

---

## 🚀 البدء السريع

### الوصول إلى Swagger UI
```
Local: http://localhost:5000/swagger
Production: https://api.tadaol.com/swagger
```

### الخطوات الأولى
1. افتح `http://localhost:5000/swagger`
2. انقر على **"Authorize"** بالأعلى
3. أدخل JWT Token
4. جرب أي Endpoint

---

## 🔐 التفويض (Authorization)

### الطريقة 1: Using JWT Token
1. انقر على زر **"Authorize"** 🔒
2. اختر **"Bearer Token"**
3. أدخل توكنك:
```
Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```
4. انقر **"Authorize"**

### الطريقة 2: Using Swagger Try-It-Out
```
GET /api/v1.0/auth/validate-token

# Header
Authorization: Bearer {token}
```

### الطريقة 3: Copy cURL Command
```bash
curl -X GET "http://localhost:5000/api/v1.0/auth/validate-token" \
  -H "Authorization: Bearer {token}" \
  -H "accept: application/json"
```

---

## 🧪 اختبار الـ API من Swagger

### Step 1: اختر Endpoint
```
مثال: POST /api/trading/create-order
```

### Step 2: انقر "Try it out"
![Try it out button]

### Step 3: ملأ البيانات
```json
{
  "symbol": "AAPL",
  "orderType": "Buy",
  "quantity": 100,
  "price": 150.50,
  "orderStrategy": "Market",
  "leverage": 1.0
}
```

### Step 4: انقر "Execute"
```
يرسل الطلب ويظهر النتيجة مباشرة
```

### Step 5: اقرأ Response
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "type": "Buy",
  "status": "Pending",
  "price": 150.50,
  "quantity": 100
}
```

---

## 📋 استكشاف الـ Endpoints

### البحث عن Endpoint
```
1. استخدم "Search" في Swagger
2. اكتب اسم الـ Endpoint
3. انقر على النتيجة
```

### تصفية حسب Tag
```
- Authentication
- Trading
- Account
- Risk
- AI
- Admin
- System
```

### فهم Response Codes
```
✅ 200 - نجح
✅ 201 - تم الإنشاء
❌ 400 - طلب غير صحيح
❌ 401 - بدون ترخيص
❌ 404 - غير موجود
```

---

## 💡 الأمثلة الشاملة

### مثال 1: تسجيل دخول كامل

#### الخطوة 1: تسجيل الدخول
```
POST /api/v1.0/auth/login

Body:
{
  "email": "user@example.com",
  "password": "SecurePass123!"
}
```

**Response**:
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "refresh_token_value",
  "expiresAt": "2025-11-23T10:00:00Z",
  "user": {
    "id": "550e8400...",
    "email": "user@example.com",
    "firstName": "أحمد",
    "roles": ["Trader"]
  }
}
```

#### الخطوة 2: نسخ Token
```
اذهب إلى زر Authorize
أدخل الـ Token
```

#### الخطوة 3: استخدم Protected Endpoint
```
GET /api/trading/portfolio
(سيعمل الآن لأن لديك Token)
```

---

### مثال 2: إنشاء أمر تداول

#### الخطوة 1: تأكد من التفويض
```
✅ تفويض نشط (يجب أن تكون مسجل دخول)
```

#### الخطوة 2: اضغط على Create Order
```
POST /api/trading/create-order
```

#### الخطوة 3: أدخل البيانات
```json
{
  "symbol": "AAPL",
  "orderType": "Buy",
  "quantity": 100,
  "price": 150.50,
  "orderStrategy": "Market",
  "leverage": 1.0
}
```

#### الخطوة 4: Execute
```
اضغط Execute وشوف النتيجة
```

#### الخطوة 5: Copy Response
```
يمكنك نسخ cURL أو شكل الـ Response
```

---

### مثال 3: الحصول على أوامر مع Pagination

```
GET /api/trading/orders?pageNumber=1&pageSize=10
```

**Query Parameters**:
- `pageNumber`: رقم الصفحة (1-based)
- `pageSize`: عدد العناصر (1-100)
- `status`: (اختياري) حالة الأمر
- `symbol`: (اختياري) رمز السهم

**Response**:
```json
{
  "items": [
    {
      "id": "550e8400...",
      "type": "Buy",
      "status": "Executed",
      "price": 150.50,
      "quantity": 100
    }
  ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 50,
  "totalPages": 5,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

---

## 🔧 الأدوات المتقدمة

### Export as cURL
```
1. اختر Endpoint
2. أكمل الحقول
3. اضغط "Execute"
4. انسخ من "cURL"
```

**مثال**:
```bash
curl -X GET "http://localhost:5000/api/trading/orders?pageNumber=1&pageSize=10" \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..." \
  -H "accept: application/json"
```

### Download OpenAPI Spec
```
1. اضغط على النقاط الثلاث بالأعلى
2. اختر "Download OpenAPI 3.1.0"
3. استخدم الملف في Postman
```

### API Schema
```
https://api.tadaol.com/swagger/v1/swagger.json
```

---

## 📱 Mobile Testing

### من الموبايل
```
1. جهز IP الـ Server
2. افتح: http://{SERVER_IP}:5000/swagger
3. اختبر الـ Endpoints
```

### من جهاز آخر على نفس الشبكة
```
1. جد IP الجهاز الخاص بك: ipconfig
2. افتح من الجهاز الآخر: http://{IP}:5000/swagger
```

---

## 🎯 حالات استخدام شاملة

### Workflow كامل: فتح أمر تداول

#### 1️⃣ تسجيل الدخول
```
POST /api/v1.0/auth/login
{
  "email": "trader@example.com",
  "password": "SecurePass123!"
}
↓
احصل على Token
```

#### 2️⃣ الحصول على الرصيد
```
GET /api/account/balance
Header: Authorization: Bearer {token}
↓
تحقق من الرصيد المتاح
```

#### 3️⃣ التحقق من المخاطر
```
POST /api/v1.0/risk/validate
{
  "accountId": "...",
  "orderSize": 100,
  "maxRiskPercent": 2.0
}
↓
تأكد أن الأمر آمن
```

#### 4️⃣ إنشاء الأمر
```
POST /api/trading/create-order
{
  "symbol": "AAPL",
  "orderType": "Buy",
  "quantity": 100,
  "price": 150.50,
  "orderStrategy": "Market",
  "leverage": 1.0
}
↓
تم إنشاء الأمر
```

#### 5️⃣ تأكيد الأمر
```
GET /api/trading/orders/{orderId}
↓
تحقق من حالة الأمر
```

---

## 📊 Monitoring & Debugging

### عرض Request Details
```
في Swagger:
1. اضغط Execute
2. انظر إلى "Request URL"
3. انظر إلى "Request Headers"
4. انظر إلى "Request Body"
```

### عرض Response Details
```
1. انظر إلى "Response Body"
2. انظر إلى "Response Headers"
3. انظر إلى "Response code"
4. تحقق من "Execution time"
```

### Copy for Debugging
```bash
# انسخ cURL وشغله من Terminal
curl -X POST "http://localhost:5000/api/trading/create-order" \
  -H "Authorization: Bearer ..." \
  -H "Content-Type: application/json" \
  -d '{"symbol":"AAPL","orderType":"Buy"...}'
```

---

## 🚨 معالجة الأخطاء في Swagger

### Error 401: Unauthorized
```
❌ المشكلة: لا يوجد Token أو Token منتهي الصلاحية
✅ الحل:
1. أضغط Authorize
2. أدخل Token جديد
3. حاول مجدداً
```

### Error 400: Bad Request
```
❌ المشكلة: بيانات غير صحيحة
✅ الحل:
1. افتح Response
2. اقرأ رسالة الخطأ
3. صحح البيانات
4. حاول مجدداً
```

### Error 404: Not Found
```
❌ المشكلة: المورد غير موجود
✅ الحل:
1. تحقق من الـ ID
2. تحقق من الـ URL
3. استخدم ID صحيح
```

### Error 429: Too Many Requests
```
❌ المشكلة: عدد الطلبات كثير
✅ الحل:
1. انتظر دقيقة واحدة
2. حاول مجدداً
3. استخدم retry logic
```

---

## 💾 Saving & Sharing

### حفظ Request
```
في Postman (إذا استوردت OpenAPI Spec):
1. أنشئ request
2. اضغط Save
3. أعطه اسم
4. استخدمه لاحقاً
```

### مشاركة Request
```
نسخ cURL:
1. Execute الـ request
2. انسخ من cURL
3. شارك مع الفريق
```

### توثيق API
```
Download OpenAPI:
1. أضغط على الأيقونة
2. اختر Download
3. استخدم الملف للتوثيق
```

---

## 🔄 Version Management

### API Versions
```
v1.0 - الإصدار الحالي
v1.1 - (مخطط)
v2.0 - (في المستقبل)
```

### التبديل بين الإصدارات
```
في Swagger:
1. ابحث عن "Version" أو "API Version"
2. اختر الإصدار المطلوب
3. ستتغير الـ Endpoints تلقائياً
```

---

## ⚙️ Configuration

### تغيير Base URL
```
في Swagger:
1. ابحث عن "Servers" 
2. اختر السيرفر
3. أو أدخل URL مخصص
```

### Local Development
```
http://localhost:5000
```

### Staging
```
https://staging-api.tadaol.com
```

### Production
```
https://api.tadaol.com
```

---

## 📚 المراجع

### Links مهمة
- **Swagger UI**: `http://localhost:5000/swagger`
- **OpenAPI JSON**: `http://localhost:5000/swagger/v1/swagger.json`
- **Swagger Docs**: https://swagger.io/
- **OpenAPI Spec**: https://spec.openapis.org/

### أدوات مساعدة
- **Postman**: https://www.postman.com/
- **Insomnia**: https://insomnia.rest/
- **REST Client (VS Code)**: الامتداد المدمج

---

## 🎯 Best Practices

### ✅ افعل
- ✅ استخدم Swagger لاختبار الـ API
- ✅ احفظ Requests مهمة
- ✅ وثق الـ Workflows المعقدة
- ✅ استخدم Environment Variables
- ✅ جرب جميع الحالات (Success, Error)

### ❌ لا تفعل
- ❌ لا تترك Tokens عامة
- ❌ لا تعدل البيانات الحساسة
- ❌ لا تستخدم Production Accounts للاختبار
- ❌ لا تشارك Screenshots مع Tokens
- ❌ لا تختبر على Production بدون تصريح

---

## 🆘 مشاكل شائعة وحلولها

| المشكلة | السبب | الحل |
|--------|------|------|
| لا أرى Swagger | الخادم مطفوء | شغل الخادم |
| Error 401 في كل شيء | Token غير صحيح | أدخل Token صحيح |
| الـ Request يأخذ وقت طويل | اتصال بطيء | انتظر أو تحقق الاتصال |
| Error 500 مستمر | خطأ في السيرفر | تواصل مع الدعم |
| لا أستطيع ملء الحقول | صيغة خاطئة | اقرأ الخطأ والصيغة |

---

## 📞 الدعم

**عند المشاكل**:
1. تحقق من Network Tab
2. انسخ Trace ID من الخطأ
3. اتصل بالدعم مع Trace ID

---

**آخر تحديث**: 22 نوفمبر 2025  
**الإصدار**: 1.0

