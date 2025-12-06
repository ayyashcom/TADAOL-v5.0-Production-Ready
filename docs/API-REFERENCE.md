# مرجع API - TADAOL Platform v5.0

## 📋 نظرة عامة

API TADAOL يوفر واجهة RESTful حديثة للتفاعل مع منصة التداول. يدعم المصادقة عبر JWT ويتوافق مع OpenAPI 3.0.

### 🔗 النقاط الأساسية
- **Base URL**: `https://api.tadaol.com/api/v1`
- **Authentication**: Bearer Token (JWT)
- **Content-Type**: `application/json`
- **API Versioning**: URL-based versioning
- **Documentation**: [Swagger UI](http://localhost:7001/swagger)

---

## 🔐 المصادقة (Authentication)

### تسجيل الدخول
```http
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@tadaol.com",
  "password": "password123"
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refreshToken": "refresh_token_here",
    "expiresIn": 3600,
    "user": {
      "id": "user_id",
      "email": "user@tadaol.com",
      "firstName": "John",
      "lastName": "Doe",
      "roles": ["Trader"]
    }
  }
}
```

### تجديد التوكن
```http
POST /api/v1/auth/refresh
Content-Type: application/json

{
  "refreshToken": "refresh_token_here"
}
```

---

## 👤 إدارة المستخدمين (Users Management)

### الحصول على بيانات المستخدم الحالي
```http
GET /api/v1/users/me
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "user_id",
    "email": "user@tadaol.com",
    "firstName": "John",
    "lastName": "Doe",
    "balance": 10000.00,
    "createdAt": "2025-01-01T00:00:00Z",
    "isActive": true,
    "roles": ["Trader"]
  }
}
```

### تحديث بيانات المستخدم
```http
PUT /api/v1/users/me
Authorization: Bearer {token}
Content-Type: application/json

{
  "firstName": "John",
  "lastName": "Smith"
}
```

### تغيير كلمة المرور
```http
POST /api/v1/users/change-password
Authorization: Bearer {token}
Content-Type: application/json

{
  "currentPassword": "oldpassword",
  "newPassword": "newpassword123"
}
```

---

## 🏦 إدارة الحسابات (Accounts Management)

### إنشاء حساب جديد
```http
POST /api/v1/accounts
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Trading Account",
  "accountType": "Live",
  "initialBalance": 10000.00
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "account_id",
    "name": "Trading Account",
    "accountType": "Live",
    "balance": {
      "amount": 10000.00,
      "currency": "USD"
    },
    "aiConsent": false,
    "createdAt": "2025-01-01T00:00:00Z"
  }
}
```

### الحصول على جميع حسابات المستخدم
```http
GET /api/v1/accounts
Authorization: Bearer {token}
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "id": "account_id",
      "name": "Trading Account",
      "accountType": "Live",
      "balance": {
        "amount": 10000.00,
        "currency": "USD"
      },
      "aiConsent": false,
      "createdAt": "2025-01-01T00:00:00Z"
    }
  ]
}
```

### الحصول على تفاصيل حساب
```http
GET /api/v1/accounts/{accountId}
Authorization: Bearer {token}
```

### تحديث حساب
```http
PUT /api/v1/accounts/{accountId}
Authorization: Bearer {token}
Content-Type: application/json

{
  "name": "Updated Account Name"
}
```

### حذف حساب
```http
DELETE /api/v1/accounts/{accountId}
Authorization: Bearer {token}
```

---

## 📈 التداول (Trading)

### تنفيذ صفقة جديدة
```http
POST /api/v1/trades
Authorization: Bearer {token}
Content-Type: application/json

{
  "accountId": "account_id",
  "symbol": "BTCUSDT",
  "tradeType": "Buy",
  "amount": {
    "amount": 0.001,
    "currency": "BTC"
  },
  "price": 45000.00
}
```

**Response:**
```json
{
  "success": true,
  "data": {
    "id": "trade_id",
    "accountId": "account_id",
    "symbol": "BTCUSDT",
    "tradeType": "Buy",
    "amount": {
      "amount": 0.001,
      "currency": "BTC"
    },
    "price": 45000.00,
    "executedAt": "2025-01-01T12:00:00Z",
    "status": "Executed"
  }
}
```

### الحصول على جميع الصفقات
```http
GET /api/v1/trades
Authorization: Bearer {token}
Query Parameters:
- accountId: string (optional)
- symbol: string (optional)
- tradeType: string (optional)
- status: string (optional)
- fromDate: datetime (optional)
- toDate: datetime (optional)
- page: int (default: 1)
- limit: int (default: 20)
```

**Response:**
```json
{
  "success": true,
  "data": {
    "trades": [
      {
        "id": "trade_id",
        "accountId": "account_id",
        "symbol": "BTCUSDT",
        "tradeType": "Buy",
        "amount": {
          "amount": 0.001,
          "currency": "BTC"
        },
        "price": 45000.00,
        "executedAt": "2025-01-01T12:00:00Z",
        "status": "Executed"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 100,
      "totalPages": 5
    }
  }
}
```

### الحصول على صفقة محددة
```http
GET /api/v1/trades/{tradeId}
Authorization: Bearer {token}
```

### إلغاء صفقة
```http
DELETE /api/v1/trades/{tradeId}
Authorization: Bearer {token}
```

---

## 📊 بيانات السوق (Market Data)

### الحصول على أسعار السوق
```http
GET /api/v1/market/tickers
Authorization: Bearer {token}
Query Parameters:
- symbols: string[] (optional)
```

**Response:**
```json
{
  "success": true,
  "data": [
    {
      "symbol": "BTCUSDT",
      "price": 45000.00,
      "change24h": 2.5,
      "volume24h": 1234567.89,
      "timestamp": "2025-01-01T12:00:00Z"
    }
  ]
}
```

### الحصول على بيانات رمز معين
```http
GET /api/v1/market/tickers/{symbol}
Authorization: Bearer {token}
```

### الحصول على الكتب الأوامر
```http
GET /api/v1/market/orderbook/{symbol}
Authorization: Bearer {token}
Query Parameters:
- limit: int (default: 100)
```

**Response:**
```json
{
  "success": true,
  "data": {
    "symbol": "BTCUSDT",
    "timestamp": "2025-01-01T12:00:00Z",
    "bids": [
      [44999.99, 0.5],
      [44999.98, 0.3]
    ],
    "asks": [
      [45000.01, 0.4],
      [45000.02, 0.6]
    ]
  }
}
```

---

## 🤖 ميزات الذكاء الاصطناعي (AI Features)

### الحصول على توصيات التداول
```http
GET /api/v1/ai/recommendations
Authorization: Bearer {token}
Query Parameters:
- accountId: string
- symbol: string (optional)
- timeframe: string (default: "1h")
```

**Response:**
```json
{
  "success": true,
  "data": {
    "recommendations": [
      {
        "symbol": "BTCUSDT",
        "action": "Buy",
        "confidence": 0.85,
        "targetPrice": 46000.00,
        "stopLoss": 44000.00,
        "reason": "Strong bullish momentum detected",
        "timestamp": "2025-01-01T12:00:00Z"
      }
    ]
  }
}
```

### تحليل الأداء
```http
GET /api/v1/ai/performance/{accountId}
Authorization: Bearer {token}
Query Parameters:
- fromDate: datetime (optional)
- toDate: datetime (optional)
```

**Response:**
```json
{
  "success": true,
  "data": {
    "totalReturn": 15.5,
    "winRate": 0.68,
    "sharpeRatio": 1.45,
    "maxDrawdown": -8.2,
    "totalTrades": 150,
    "winningTrades": 102,
    "losingTrades": 48
  }
}
```

---

## 🔔 الإشعارات (Notifications)

### الحصول على الإشعارات
```http
GET /api/v1/notifications
Authorization: Bearer {token}
Query Parameters:
- unreadOnly: boolean (default: false)
- page: int (default: 1)
- limit: int (default: 20)
```

**Response:**
```json
{
  "success": true,
  "data": {
    "notifications": [
      {
        "id": "notification_id",
        "title": "Trade Executed",
        "message": "Your BTCUSDT buy order has been executed",
        "type": "Trade",
        "isRead": false,
        "createdAt": "2025-01-01T12:00:00Z"
      }
    ],
    "pagination": {
      "page": 1,
      "limit": 20,
      "total": 50,
      "totalPages": 3
    },
    "unreadCount": 5
  }
}
```

### تعيين الإشعارات كمقروءة
```http
PUT /api/v1/notifications/{notificationId}/read
Authorization: Bearer {token}
```

### تعيين جميع الإشعارات كمقروءة
```http
PUT /api/v1/notifications/read-all
Authorization: Bearer {token}
```

---

## 📈 التحليلات والتقارير (Analytics)

### تقرير الأداء الشهري
```http
GET /api/v1/analytics/performance/{accountId}
Authorization: Bearer {token}
Query Parameters:
- period: string (month, quarter, year)
- year: int (default: current year)
```

**Response:**
```json
{
  "success": true,
  "data": {
    "period": "2025-01",
    "totalReturn": 5.2,
    "bestTrade": {
      "symbol": "ETHUSDT",
      "profit": 450.00,
      "percentage": 12.5
    },
    "worstTrade": {
      "symbol": "ADAUSDT",
      "loss": -120.00,
      "percentage": -3.2
    },
    "tradesCount": 25,
    "winRate": 0.68,
    "profitFactor": 1.85
  }
}
```

---

## 🏥 فحوصات النظام (Health Checks)

### فحص صحة النظام
```http
GET /api/v1/health
```

**Response:**
```json
{
  "status": "Healthy",
  "checks": {
    "database": "Healthy",
    "redis": "Healthy",
    "binance": "Healthy"
  },
  "timestamp": "2025-01-01T12:00:00Z"
}
```

### فحص صحة قاعدة البيانات
```http
GET /api/v1/health/database
```

### فحص صحة الخدمات الخارجية
```http
GET /api/v1/health/external
```

---

## ❌ معالجة الأخطاء (Error Handling)

### تنسيق الأخطاء
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Invalid input data",
    "details": [
      {
        "field": "email",
        "message": "Email is required"
      }
    ]
  },
  "timestamp": "2025-01-01T12:00:00Z"
}
```

### أكواد الأخطاء الشائعة
- `UNAUTHORIZED`: 401 - غير مصرح بالوصول
- `FORBIDDEN`: 403 - ممنوع الوصول
- `NOT_FOUND`: 404 - المورد غير موجود
- `VALIDATION_ERROR`: 400 - خطأ في البيانات
- `BUSINESS_ERROR`: 422 - خطأ في منطق العمل
- `INTERNAL_ERROR`: 500 - خطأ داخلي في الخادم
- `SERVICE_UNAVAILABLE`: 503 - الخدمة غير متاحة

---

## 📋 المعدلات (Rate Limiting)

### حدود الطلبات
- **Anonymous**: 100 requests/hour
- **Authenticated**: 1000 requests/hour
- **Premium**: 5000 requests/hour

### Headers
```http
X-RateLimit-Limit: 1000
X-RateLimit-Remaining: 999
X-RateLimit-Reset: 1640995200
```

---

## 🔗 Webhooks

### إعداد Webhook
```http
POST /api/v1/webhooks
Authorization: Bearer {token}
Content-Type: application/json

{
  "url": "https://your-app.com/webhook",
  "events": ["trade.executed", "account.updated"],
  "secret": "webhook_secret"
}
```

### payload نموذج Webhook
```json
{
  "event": "trade.executed",
  "data": {
    "tradeId": "trade_id",
    "accountId": "account_id",
    "symbol": "BTCUSDT",
    "action": "Buy",
    "amount": 0.001,
    "price": 45000.00
  },
  "timestamp": "2025-01-01T12:00:00Z"
}
```

---

## 🛠️ SDKs والمكتبات

### C#/.NET
```bash
Install-Package Tadaol.SDK
```

```csharp
var client = new TadaolClient("your-api-key");
var accounts = await client.Accounts.GetAsync();
```

### JavaScript/TypeScript
```bash
npm install @tadaol/sdk
```

```javascript
import { TadaolClient } from '@tadaol/sdk';

const client = new TadaolClient('your-api-key');
const accounts = await client.accounts.getAll();
```

### Python
```bash
pip install tadaol-sdk
```

```python
from tadaol import TadaolClient

client = TadaolClient('your-api-key')
accounts = client.accounts.get_all()
```

---

## 📞 الدعم والمساعدة

### التوثيق التفاعلي
- **Swagger UI**: [http://localhost:7001/swagger](http://localhost:7001/swagger)
- **ReDoc**: [http://localhost:7001/redoc](http://localhost:7001/redoc)
- **Postman Collection**: [Download](./postman-collection.json)

### التواصل
- **Email**: api-support@tadaol.com
- **Documentation**: [docs.tadaol.com](https://docs.tadaol.com)
- **Status Page**: [status.tadaol.com](https://status.tadaol.com)

---

**TADAOL API v5.0 - مصممة للمطورين والشركات**

*واجهة برمجية قوية ومرنة للتداول الذكي* 🚀
