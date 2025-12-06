# 🚨 Error Handling & Common Issues Guide
**دليل شامل لمعالجة الأخطاء والمشاكل الشائعة**

---

## HTTP Status Codes

| الكود | الحالة | المعنى | الإجراء |
|------|-------|--------|--------|
| 200 | OK | العملية نجحت | لا تفعل شيء - كل شيء بخير |
| 201 | Created | تم إنشاء المورد | تم إنشاء الأمر/المستخدم بنجاح |
| 204 | No Content | نجحت بدون محتوى | حذف ناجح |
| 400 | Bad Request | طلب غير صحيح | تحقق من البيانات المرسلة |
| 401 | Unauthorized | بدون ترخيص | سجل الدخول أولاً أو حدث الـ Token |
| 403 | Forbidden | ممنوع | ليس لديك صلاحيات |
| 404 | Not Found | غير موجود | المورد لا يوجد |
| 409 | Conflict | تضارب | البيانات مكررة أو متضاربة |
| 422 | Unprocessable Entity | لا يمكن معالجته | البيانات غير صحيحة |
| 429 | Too Many Requests | عدد الطلبات كثير | انتظر ثم حاول مجدداً |
| 500 | Internal Server Error | خطأ في السيرفر | حاول لاحقاً |
| 503 | Service Unavailable | الخدمة غير متاحة | السيرفر مغلق |

---

## Error Response Format

### Standard Error
```json
{
  "statusCode": 400,
  "message": "Bad request",
  "errorCode": "INVALID_REQUEST",
  "timestamp": "2025-11-22T10:00:00Z",
  "traceId": "0HN1GCQF3E7ED:00000001"
}
```

### Validation Error
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": {
    "email": [
      "Email is required",
      "Invalid email format"
    ],
    "password": [
      "Password must be at least 8 characters",
      "Password must contain uppercase letter"
    ]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### Business Logic Error
```json
{
  "statusCode": 409,
  "message": "Insufficient balance",
  "errorCode": "INSUFFICIENT_BALANCE",
  "details": {
    "required": 1000,
    "available": 500
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```

---

## 🔐 Authentication Errors

### 401 Unauthorized - Invalid Credentials
```json
{
  "statusCode": 401,
  "message": "Invalid email or password",
  "errorCode": "INVALID_CREDENTIALS",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تحقق من البريد الإلكتروني وكلمة المرور
- ✅ تأكد من تفعيل الحساب
- ✅ جرب إعادة تعيين كلمة المرور إذا نسيتها

### 401 Unauthorized - Token Expired
```json
{
  "statusCode": 401,
  "message": "Token expired",
  "errorCode": "TOKEN_EXPIRED",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
```typescript
// استخدم refresh token للحصول على token جديد
const response = await api.post('/api/v1.0/auth/refresh', {
  refreshToken: localStorage.getItem('refreshToken')
});
const newToken = response.data.token;
localStorage.setItem('token', newToken);
```

### 401 Unauthorized - Invalid Token
```json
{
  "statusCode": 401,
  "message": "Invalid token",
  "errorCode": "INVALID_TOKEN",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ سجل الدخول من جديد
- ✅ امسح التخزين المحلي
- ✅ أعد تحميل الصفحة

### 403 Forbidden - Insufficient Permissions
```json
{
  "statusCode": 403,
  "message": "You don't have permission to perform this action",
  "errorCode": "INSUFFICIENT_PERMISSIONS",
  "requiredRole": "Admin",
  "yourRole": "Trader",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تطلب صلاحيات أعلى - اتصل بالمسؤول
- ✅ استخدم حساب مسؤول

---

## 🛒 Trading Errors

### 409 Conflict - Insufficient Balance
```json
{
  "statusCode": 409,
  "message": "Insufficient balance",
  "errorCode": "INSUFFICIENT_BALANCE",
  "details": {
    "required": 15050.00,
    "available": 10000.00,
    "deficit": 5050.00
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ إيداع أموال إضافية
- ✅ قلل حجم الأمر
- ✅ استخدم رافعة مالية أقل

### 422 Unprocessable - Invalid Order Size
```json
{
  "statusCode": 422,
  "message": "Invalid order size",
  "errorCode": "INVALID_ORDER_SIZE",
  "details": {
    "minSize": 0.01,
    "maxSize": 1000000,
    "requested": 1000001
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تأكد أن حجم الأمر بين الحد الأدنى والأقصى
- ✅ تابع رسائل الخطأ للحدود الدقيقة

### 409 Conflict - Market Closed
```json
{
  "statusCode": 409,
  "message": "Market is closed",
  "errorCode": "MARKET_CLOSED",
  "details": {
    "marketStatus": "Closed",
    "openTime": "2025-11-23T08:00:00Z",
    "closeTime": "2025-11-22T17:00:00Z"
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ انتظر فتح السوق
- ✅ استخدم أوامر "After Hours"

### 409 Conflict - Position Already Exists
```json
{
  "statusCode": 409,
  "message": "Position already exists",
  "errorCode": "POSITION_EXISTS",
  "details": {
    "symbol": "AAPL",
    "existingQuantity": 100
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ أضف إلى المركز الموجود
- ✅ أو أغلق المركز الحالي

---

## ⚠️ Risk Management Errors

### 422 Unprocessable - Risk Limit Exceeded
```json
{
  "statusCode": 422,
  "message": "Risk limit exceeded",
  "errorCode": "RISK_LIMIT_EXCEEDED",
  "details": {
    "riskPercent": 5.0,
    "maxRiskPercent": 2.0,
    "accountValue": 100000,
    "maxRiskAmount": 2000,
    "requestedRisk": 5000
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ قلل حجم الأمر
- ✅ قلل الرافعة المالية
- ✅ أغلق بعض المراكز

### 422 Unprocessable - Leverage Limit Exceeded
```json
{
  "statusCode": 422,
  "message": "Leverage limit exceeded",
  "errorCode": "LEVERAGE_EXCEEDED",
  "details": {
    "requestedLeverage": 100,
    "maxLeverage": 50
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ قلل الرافعة المالية
- ✅ استخدم رافعة ≤ 50

### 422 Unprocessable - Daily Loss Limit Exceeded
```json
{
  "statusCode": 422,
  "message": "Daily loss limit exceeded",
  "errorCode": "DAILY_LOSS_LIMIT_EXCEEDED",
  "details": {
    "dailyLoss": -1500,
    "dailyLimit": -1000,
    "exceedBy": 500
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ توقف عن التداول اليوم
- ✅ حاول غداً

---

## 📧 Account Errors

### 404 Not Found - Account Not Found
```json
{
  "statusCode": 404,
  "message": "Account not found",
  "errorCode": "ACCOUNT_NOT_FOUND",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تأكد من معرف الحساب
- ✅ أنشئ حساب جديد

### 409 Conflict - Account Already Exists
```json
{
  "statusCode": 409,
  "message": "Account already exists",
  "errorCode": "ACCOUNT_EXISTS",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ استخدم حسابك الموجود
- ✅ لا تنشئ حسابات مكررة

### 422 Unprocessable - Invalid Deposit Amount
```json
{
  "statusCode": 422,
  "message": "Invalid deposit amount",
  "errorCode": "INVALID_DEPOSIT_AMOUNT",
  "details": {
    "minAmount": 10,
    "maxAmount": 100000,
    "requested": 500000
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ استخدم مبلغ بين الحد الأدنى والأقصى
- ✅ اتصل بالدعم للمبالغ الأكبر

---

## 🚫 Validation Errors

### 400 Bad Request - Missing Required Fields
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": {
    "email": ["Email is required"],
    "password": ["Password is required"],
    "firstName": ["First name is required"]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
```typescript
// تأكد من إرسال جميع الحقول المطلوبة
const userData = {
  email: "user@example.com",      // ✅ مطلوب
  password: "SecurePass123!",     // ✅ مطلوب
  firstName: "أحمد",              // ✅ مطلوب
  lastName: "محمد",               // ✅ مطلوب
  phoneNumber: "+966501234567",   // ✅ اختياري
  acceptTerms: true               // ✅ مطلوب
};
```

### 400 Bad Request - Invalid Email Format
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": {
    "email": ["Invalid email format"]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ استخدم بريد إلكتروني صحيح: user@example.com
- ✅ تحقق من الكتابة الصحيحة

### 400 Bad Request - Weak Password
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": {
    "password": [
      "Password must be at least 8 characters long",
      "Password must contain at least one uppercase letter",
      "Password must contain at least one lowercase letter",
      "Password must contain at least one digit",
      "Password must contain at least one special character"
    ]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
```typescript
// استخدم كلمة مرور قوية
// متطلبات: 8+ أحرف، أحرف كبيرة، صغيرة، أرقام، رموز
const validPassword = "MySecure123!";     // ✅ صحيح
const invalidPassword = "password";        // ❌ ضعيف
```

### 400 Bad Request - Phone Number Invalid
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": {
    "phoneNumber": ["Invalid phone number format"]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ استخدم صيغة صحيحة: +966501234567
- ✅ تضمن كود الدولة

---

## 🔍 Not Found Errors

### 404 Not Found - Order Not Found
```json
{
  "statusCode": 404,
  "message": "Order not found",
  "errorCode": "ORDER_NOT_FOUND",
  "details": {
    "orderId": "550e8400-e29b-41d4-a716-446655440000"
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تحقق من معرف الأمر
- ✅ قد يكون الأمر قد تم حذفه
- ✅ عدّل البحث عن الأمر

### 404 Not Found - User Not Found
```json
{
  "statusCode": 404,
  "message": "User not found",
  "errorCode": "USER_NOT_FOUND",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ تحقق من البريد الإلكتروني
- ✅ تأكد من تسجيل المستخدم

---

## 🔄 Rate Limiting Errors

### 429 Too Many Requests
```json
{
  "statusCode": 429,
  "message": "Too many requests",
  "errorCode": "RATE_LIMIT_EXCEEDED",
  "details": {
    "retryAfter": 60,
    "limit": 100,
    "period": "1 minute"
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
```typescript
// انتظر قبل إرسال طلبات جديدة
setTimeout(() => {
  // جرب مجدداً بعد 60 ثانية
}, 60000);

// أو استخدم exponential backoff
async function retryWithBackoff(apiCall, maxRetries = 3) {
  for (let i = 0; i < maxRetries; i++) {
    try {
      return await apiCall();
    } catch (error) {
      if (error.response?.status === 429 && i < maxRetries - 1) {
        const delay = Math.pow(2, i) * 1000; // 1s, 2s, 4s
        await new Promise(resolve => setTimeout(resolve, delay));
      } else {
        throw error;
      }
    }
  }
}
```

---

## 💥 Server Errors

### 500 Internal Server Error
```json
{
  "statusCode": 500,
  "message": "An unexpected error occurred",
  "errorCode": "INTERNAL_SERVER_ERROR",
  "traceId": "0HN1GCQF3E7ED:00000001",
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ جرب الطلب مجدداً
- ✅ اتصل بالدعم الفني
- ✅ استخدم Trace ID في التقرير

### 503 Service Unavailable
```json
{
  "statusCode": 503,
  "message": "Service temporarily unavailable",
  "errorCode": "SERVICE_UNAVAILABLE",
  "details": {
    "maintenanceUntil": "2025-11-22T12:00:00Z"
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```
**الحل**:
- ✅ انتظر اكتمال الصيانة
- ✅ تحقق من حالة الخدمة

---

## 🛠️ Error Handling Best Practices

### 1. Global Error Handler
```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL
});

api.interceptors.response.use(
  response => response,
  error => {
    // معالجة الأخطاء هنا
    if (error.response?.status === 401) {
      // إعادة توجيه إلى تسجيل الدخول
      window.location.href = '/login';
    } else if (error.response?.status === 403) {
      // عدم وجود صلاحيات
      showNotification('لا تملك صلاحيات كافية', 'error');
    } else if (error.response?.status === 429) {
      // حد أقصى للطلبات
      showNotification('عدد الطلبات كثير، حاول لاحقاً', 'warning');
    }
    return Promise.reject(error);
  }
);
```

### 2. Component Error Handling
```typescript
function OrderForm() {
  const [errors, setErrors] = useState<Record<string, string[]>>({});
  const [loading, setLoading] = useState(false);

  async function handleSubmit(formData) {
    setLoading(true);
    setErrors({});
    
    try {
      const response = await api.post('/api/trading/create-order', formData);
      // نجاح
      showSuccessMessage('تم إنشاء الأمر');
    } catch (error) {
      if (axios.isAxiosError(error)) {
        if (error.response?.data?.errors) {
          // أخطاء التحقق
          setErrors(error.response.data.errors);
        } else {
          // خطأ عام
          showErrorMessage(error.response?.data?.message || 'حدث خطأ');
        }
      }
    } finally {
      setLoading(false);
    }
  }

  return (
    <form onSubmit={handleSubmit}>
      {/* عرض الأخطاء */}
      {errors.symbol && (
        <div className="error">{errors.symbol[0]}</div>
      )}
      {/* الحقول الأخرى */}
    </form>
  );
}
```

### 3. Retry Logic
```typescript
async function apiCallWithRetry<T>(
  fn: () => Promise<T>,
  maxRetries = 3
): Promise<T> {
  for (let i = 0; i < maxRetries; i++) {
    try {
      return await fn();
    } catch (error) {
      if (i === maxRetries - 1) throw error;
      
      const delay = Math.pow(2, i) * 1000;
      await new Promise(r => setTimeout(r, delay));
    }
  }
  throw new Error('Max retries exceeded');
}

// الاستخدام
const portfolio = await apiCallWithRetry(
  () => api.get('/api/trading/portfolio')
);
```

---

## 📋 Debugging Checklist

- [ ] تحقق من الـ Network Tab في المتصفح
- [ ] تحقق من Response Headers
- [ ] اقرأ رسالة الخطأ بالكامل
- [ ] تحقق من Trace ID (للخوادم)
- [ ] جرب نفس الطلب في Postman
- [ ] تحقق من البيانات المرسلة
- [ ] تحقق من صلاحياتك
- [ ] جرب من متصفح آخر
- [ ] امسح Cache و Cookies
- [ ] تحقق من اتصالك بالإنترنت

---

## 📞 Contact Support

عند وجود خطأ:
1. اجمع معلومات الخطأ
2. احفظ Trace ID
3. اجمع Steps to Reproduce
4. تواصل مع الدعم

**معلومات مهمة**:
```
- Trace ID: من الخطأ
- Timestamp: وقت الخطأ
- Status Code: كود HTTP
- Error Code: من الخطأ
- Browser/Device: متصفح أو جهاز
- Steps: خطوات لإعادة الخطأ
```

---

**آخر تحديث**: 22 نوفمبر 2025
**الإصدار**: 1.0

