# 🚀 دليل البدء السريع - Frontend Developer
**اقرأ هذا أولاً!**

---

## 1️⃣ معلومات الاتصال الأساسية

```
Base URL: https://api.tadaol.com
API Version: v1.0
Timeout: 30 seconds
```

---

## 2️⃣ الخطوات الأولى (5 دقائق)

### أ. التسجيل
```typescript
const registerResponse = await fetch('/api/v1.0/auth/register', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    email: 'user@example.com',
    password: 'SecurePass123!',
    confirmPassword: 'SecurePass123!',
    firstName: 'أحمد',
    lastName: 'محمد',
    phoneNumber: '+966501234567',
    acceptTerms: true
  })
});
```

### ب. تسجيل الدخول
```typescript
const loginResponse = await fetch('/api/v1.0/auth/login', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    email: 'user@example.com',
    password: 'SecurePass123!',
    rememberMe: true
  })
});

const { token, refreshToken } = await loginResponse.json();
localStorage.setItem('token', token);
```

### ج. استخدام الـ Token
```typescript
const headers = {
  'Authorization': `Bearer ${localStorage.getItem('token')}`
};
```

---

## 3️⃣ أهم الـ Endpoints

### 📋 Authentication
```
POST   /api/v1.0/auth/login
POST   /api/v1.0/auth/register
POST   /api/v1.0/auth/refresh
POST   /api/v1.0/auth/logout
GET    /api/v1.0/auth/profile
GET    /api/v1.0/auth/validate-token
```

### 💰 Trading
```
POST   /api/trading/create-order
GET    /api/trading/orders
GET    /api/trading/orders/{id}
DELETE /api/trading/orders/{id}
GET    /api/trading/positions
GET    /api/trading/portfolio
GET    /api/trading/trades
```

### 📊 Account
```
GET    /api/account/balance
GET    /api/account/details
POST   /api/account/deposit
POST   /api/account/withdraw
```

### ⚠️ Risk Management
```
GET    /api/v1.0/risk/limits
POST   /api/v1.0/risk/validate
GET    /api/v1.0/risk/portfolio/{accountId}/risk
GET    /api/v1.0/risk/analytics
```

### 🤖 AI & Predictions
```
POST   /api/ai/predict
POST   /api/ai/features/extract
GET    /api/ai/models/status
POST   /api/ai/approve-action
```

---

## 4️⃣ Axios Setup (الموصى به)

```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL || 'http://localhost:5000',
  timeout: 30000,
  headers: {
    'Content-Type': 'application/json'
  }
});

// Add token to requests
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Handle token expiration
api.interceptors.response.use(
  (response) => response,
  async (error) => {
    if (error.response?.status === 401) {
      // Try to refresh token
      const refreshToken = localStorage.getItem('refreshToken');
      if (refreshToken) {
        try {
          const { data } = await axios.post('/api/v1.0/auth/refresh', {
            refreshToken
          });
          localStorage.setItem('token', data.token);
          // Retry original request
          error.config.headers.Authorization = `Bearer ${data.token}`;
          return api(error.config);
        } catch {
          // Redirect to login
          window.location.href = '/login';
        }
      }
    }
    return Promise.reject(error);
  }
);

export default api;
```

---

## 5️⃣ استخدام في React

### Component Example
```typescript
import { useEffect, useState } from 'react';
import api from './api';

function OrdersList() {
  const [orders, setOrders] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    fetchOrders();
  }, []);

  const fetchOrders = async () => {
    try {
      const { data } = await api.get('/api/trading/orders', {
        params: { pageNumber: 1, pageSize: 10 }
      });
      setOrders(data.items);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Error fetching orders');
    } finally {
      setLoading(false);
    }
  };

  if (loading) return <div>جاري التحميل...</div>;
  if (error) return <div>خطأ: {error}</div>;

  return (
    <div>
      <h2>الأوامر ({orders.length})</h2>
      {orders.map(order => (
        <div key={order.id}>
          <p>الرمز: {order.type}</p>
          <p>السعر: {order.price}</p>
          <p>الكمية: {order.quantity}</p>
        </div>
      ))}
    </div>
  );
}
```

---

## 6️⃣ معالجة الأخطاء

```typescript
// Standard error response
{
  "statusCode": 400,
  "message": "Invalid request",
  "errors": {
    "field": ["Error message"]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}

// Handle in code
try {
  await api.post('/endpoint', data);
} catch (error) {
  if (axios.isAxiosError(error)) {
    const errors = error.response?.data?.errors;
    console.error('Validation errors:', errors);
  }
}
```

---

## 7️⃣ Response Format

### Success Response (200, 201)
```json
{
  "success": true,
  "data": { /* ... */ },
  "message": "Operation successful"
}
```

### Paginated Response
```json
{
  "items": [ /* ... */ ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 50,
  "totalPages": 5,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

### Error Response (400, 401, 500)
```json
{
  "statusCode": 400,
  "message": "Validation failed",
  "errors": { /* ... */ },
  "timestamp": "2025-11-22T10:00:00Z"
}
```

---

## 8️⃣ Common Tasks

### إنشاء أمر تداول
```typescript
const order = await api.post('/api/trading/create-order', {
  symbol: 'AAPL',
  orderType: 'Buy',
  quantity: 100,
  price: 150.50,
  orderStrategy: 'Market',
  leverage: 1.0
});
```

### الحصول على المحفظة
```typescript
const portfolio = await api.get('/api/trading/portfolio');
console.log(portfolio.data.totalValue);
```

### تحديث الملف الشخصي
```typescript
const profile = await api.get('/api/v1.0/auth/profile');
console.log(profile.data);
```

### الحصول على الرصيد
```typescript
const balance = await api.get('/api/account/balance');
console.log(balance.data);
```

---

## 9️⃣ نصائح الأداء

- ✅ استخدم Pagination دائماً (pageSize: 10-50)
- ✅ استخدم الـ Cache الموجود (expire: 5 دقائق)
- ✅ أغلق الاتصالات غير المستخدمة
- ✅ استخدم Debounce للبحث
- ✅ لا تعيد الطلب مباشرة، استخدم retry logic

---

## 🔟 التحقق من API Health

```typescript
// Health check
const health = await fetch('http://localhost:5000/health');
console.log('API Status:', health.status === 200 ? 'OK' : 'Down');
```

---

## Environment Variables

```env
REACT_APP_API_URL=http://localhost:5000
REACT_APP_TIMEOUT=30000
REACT_APP_LOG_LEVEL=debug
```

---

## 📞 عند وجود مشكلة

1. ✅ تحقق من الـ Token (لم ينتهِ؟)
2. ✅ تحقق من الـ Network (اتصال النت؟)
3. ✅ اقرأ رسالة الخطأ
4. ✅ تحقق من البيانات المرسلة
5. ✅ جرب من Postman أولاً

---

## 🎯 المراجع السريعة

- **Swagger UI**: `http://localhost:5000/swagger`
- **Full Docs**: `/docs/BACKEND-DOCUMENTATION-COMPLETE.md`
- **Status Codes**: `/docs/TROUBLESHOOTING.md`

---

**حظاً موفقاً مع التطوير! 🚀**

