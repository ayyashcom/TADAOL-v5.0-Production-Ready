# 📚 التوثيق الشامل للخلفية - TADAOL v5.0
**تاريخ الإنشاء**: 22 نوفمبر 2025  
**الإصدار**: 1.0 - نسخة نهائية شاملة  
**الحالة**: ✅ جاهز للاستخدام

---

## 📋 جدول المحتويات

1. [البنية المعمارية](#-البنية-المعمارية)
2. [API Endpoints](#-api-endpoints)
3. [Data Transfer Objects (DTOs)](#-data-transfer-objects)
4. [Models & Entities](#-models--entities)
5. [الموارد والخدمات](#-الموارد-والخدمات)
6. [الترخيص والأمان](#-الترخيص-والأمان)
7. [معالجة الأخطاء](#-معالجة-الأخطاء)
8. [أمثلة الاستخدام](#-أمثلة-الاستخدام)

---

## 🏗️ البنية المعمارية

```
┌─────────────────────────────────────────┐
│         Frontend (React/Vue)             │
└─────────────────┬───────────────────────┘
                  │ HTTP/REST
                  ▼
┌─────────────────────────────────────────┐
│     API Layer (ASP.NET Core)             │
│  Controllers | Validation | Middleware  │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────┴───────────────────────┐
│  Application Layer (Business Logic)      │
│  CQRS | Handlers | Services | DTOs      │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────┴───────────────────────┐
│    Domain Layer (Business Rules)         │
│  Entities | Value Objects | Enums       │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────┴───────────────────────┐
│  Infrastructure Layer (Data Access)      │
│  EF Core | Repositories | Services      │
└─────────────────┬───────────────────────┘
                  │
┌─────────────────┴───────────────────────┐
│    PostgreSQL Database                   │
│  Tables | Indexes | Constraints         │
└──────────────────────────────────────────┘
```

### الطبقات الأربع:

#### 1️⃣ **API Layer** (`Tadaol.API`)
- **المسؤولية**: استقبال الطلبات والرد على الاستجابات
- **المكونات**:
  - Controllers (8 أجهزة تحكم)
  - Middleware (معالجات الأخطاء)
  - Startup Configuration
  - Swagger/OpenAPI Configuration

#### 2️⃣ **Application Layer** (`Tadaol.Application`)
- **المسؤولية**: تنفيذ المنطق التجاري
- **المكونات**:
  - CQRS Pattern (Commands & Queries)
  - Business Handlers
  - Services
  - DTOs
  - Validation Rules

#### 3️⃣ **Domain Layer** (`Tadaol.Domain`)
- **المسؤولية**: تعريف قواعد العمل الأساسية
- **المكونات**:
  - Entities (كائنات العمل)
  - Value Objects
  - Enums
  - Specifications
  - Domain Exceptions

#### 4️⃣ **Infrastructure Layer** (`Tadaol.Infrastructure`)
- **المسؤولية**: الوصول إلى البيانات والخدمات الخارجية
- **المكونات**:
  - Entity Framework Core
  - Repositories
  - Database Configuration
  - External Services

---

## 🔗 API Endpoints

### **1. Authentication Controller** (`/api/v1.0/auth`)

#### **POST** `/login`
تسجيل دخول المستخدم
```http
POST /api/v1.0/auth/login HTTP/1.1
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePass123!",
  "rememberMe": false
}
```
**Response (200 OK)**:
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "refresh_token_value",
  "expiresAt": "2025-11-23T10:00:00Z",
  "user": {
    "id": "user-id",
    "email": "user@example.com",
    "firstName": "أحمد",
    "lastName": "محمد",
    "roles": ["Trader"]
  },
  "message": "Login successful"
}
```

#### **POST** `/register`
تسجيل مستخدم جديد
```http
POST /api/v1.0/auth/register HTTP/1.1
Content-Type: application/json

{
  "email": "newuser@example.com",
  "password": "SecurePass123!",
  "confirmPassword": "SecurePass123!",
  "firstName": "أحمد",
  "lastName": "محمد",
  "phoneNumber": "+966501234567",
  "acceptTerms": true
}
```
**Response (201 Created)**:
```json
{
  "success": true,
  "token": "jwt_token",
  "refreshToken": "refresh_token",
  "user": { ... },
  "message": "Registration successful"
}
```

#### **POST** `/refresh`
تحديث JWT Token
```http
POST /api/v1.0/auth/refresh HTTP/1.1
Content-Type: application/json

{
  "refreshToken": "existing_refresh_token"
}
```

#### **POST** `/logout`
تسجيل خروج المستخدم
```http
POST /api/v1.0/auth/logout HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/validate-token`
التحقق من صحة الـ Token
```http
GET /api/v1.0/auth/validate-token HTTP/1.1
Authorization: Bearer {token}
```
**Response**:
```json
{
  "valid": true,
  "user": { ... },
  "expiresAt": "2025-11-23T10:00:00Z"
}
```

#### **GET** `/profile`
الحصول على بيانات الملف الشخصي
```http
GET /api/v1.0/auth/profile HTTP/1.1
Authorization: Bearer {token}
```

#### **POST** `/password-reset/request`
طلب إعادة تعيين كلمة المرور
```http
POST /api/v1.0/auth/password-reset/request HTTP/1.1
Content-Type: application/json

{
  "email": "user@example.com"
}
```

#### **POST** `/password-reset/confirm`
تأكيد إعادة تعيين كلمة المرور
```http
POST /api/v1.0/auth/password-reset/confirm HTTP/1.1
Content-Type: application/json

{
  "token": "reset_token",
  "newPassword": "NewSecurePass123!",
  "confirmPassword": "NewSecurePass123!"
}
```

---

### **2. Trading Controller** (`/api/trading`)

#### **POST** `/create-order`
إنشاء أمر تداول جديد
```http
POST /api/trading/create-order HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "symbol": "AAPL",
  "orderType": "Buy",
  "quantity": 100,
  "price": 150.50,
  "orderStrategy": "Market",
  "leverage": 1.0
}
```
**Response (201 Created)**:
```json
{
  "id": "order-uuid",
  "type": "Buy",
  "status": "Pending",
  "price": 150.50,
  "quantity": 100,
  "createdAt": "2025-11-22T10:00:00Z",
  "executedAt": null
}
```

#### **GET** `/orders`
الحصول على قائمة الأوامر
```http
GET /api/trading/orders?pageNumber=1&pageSize=10 HTTP/1.1
Authorization: Bearer {token}
```
**Response**:
```json
{
  "items": [ { order_dto }, ... ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 50,
  "totalPages": 5,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

#### **GET** `/orders/{id}`
الحصول على تفاصيل أمر واحد
```http
GET /api/trading/orders/order-uuid HTTP/1.1
Authorization: Bearer {token}
```

#### **DELETE** `/orders/{id}`
إلغاء أمر تداول
```http
DELETE /api/trading/orders/order-uuid HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/positions`
الحصول على قائمة المراكز المفتوحة
```http
GET /api/trading/positions HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/portfolio`
الحصول على بيانات المحفظة
```http
GET /api/trading/portfolio HTTP/1.1
Authorization: Bearer {token}
```
**Response**:
```json
{
  "totalValue": 50000.00,
  "availableBalance": 25000.00,
  "totalPnL": 5000.00,
  "totalProfitLoss": 10.5,
  "positions": [ ... ]
}
```

#### **GET** `/trades`
الحصول على قائمة العمليات المنفذة
```http
GET /api/trading/trades HTTP/1.1
Authorization: Bearer {token}
```

#### **POST** `/evaluate-signal`
تقييم إشارة تداول
```http
POST /api/trading/evaluate-signal HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "symbol": "AAPL",
  "signalType": "BUY",
  "confidence": 0.95,
  "technical_indicators": { ... }
}
```

---

### **3. Risk Controller** (`/api/v1.0/risk`)

#### **GET** `/limits`
الحصول على حدود المخاطر
```http
GET /api/v1.0/risk/limits HTTP/1.1
Authorization: Bearer {token}
```

#### **POST** `/validate`
التحقق من صحة الأمر من حيث المخاطر
```http
POST /api/v1.0/risk/validate HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "accountId": "account-uuid",
  "orderSize": 100,
  "maxRiskPercent": 2.0
}
```

#### **GET** `/portfolio/{accountId}/risk`
الحصول على تقييم المخاطر للمحفظة
```http
GET /api/v1.0/risk/portfolio/account-uuid/risk HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/analytics`
الحصول على تحليلات المخاطر
```http
GET /api/v1.0/risk/analytics HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/audits` (Admin Only)
الحصول على سجل التدقيق
```http
GET /api/v1.0/risk/audits HTTP/1.1
Authorization: Bearer {token}
```

---

### **4. Account Controller** (`/api/account`)

#### **GET** `/balance`
الحصول على رصيد الحساب
```http
GET /api/account/balance HTTP/1.1
Authorization: Bearer {token}
```

#### **GET** `/details`
الحصول على تفاصيل الحساب
```http
GET /api/account/details HTTP/1.1
Authorization: Bearer {token}
```

#### **POST** `/deposit`
إيداع أموال
```http
POST /api/account/deposit HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "amount": 1000.00,
  "paymentMethod": "BankTransfer"
}
```

#### **POST** `/withdraw`
سحب أموال
```http
POST /api/account/withdraw HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "amount": 500.00,
  "bankDetails": { ... }
}
```

---

### **5. AI Controller** (`/api/ai`)

#### **POST** `/predict`
الحصول على تنبؤات الذكاء الاصطناعي
```http
POST /api/ai/predict HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "symbol": "AAPL",
  "marketData": { ... }
}
```

#### **POST** `/features/extract`
استخراج الميزات من بيانات السوق
```http
POST /api/ai/features/extract HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "symbol": "AAPL",
  "marketData": { ... }
}
```

#### **GET** `/models/status`
الحصول على حالة نماذج الذكاء الاصطناعي
```http
GET /api/ai/models/status HTTP/1.1
Authorization: Bearer {token}
```
**Response**:
```json
{
  "models": [
    {
      "name": "SignalPredictor",
      "status": "Active",
      "version": "1.0.0",
      "lastTrained": "2025-11-01T00:00:00Z",
      "accuracy": 0.87
    },
    {
      "name": "FeatureExtractor",
      "status": "Active",
      "version": "1.0.0",
      "lastTrained": "2025-11-01T00:00:00Z",
      "accuracy": 0.92
    }
  ],
  "timestamp": "2025-11-22T10:00:00Z"
}
```

#### **POST** `/approve-action`
الموافقة على إجراء من نموذج الذكاء الاصطناعي
```http
POST /api/ai/approve-action HTTP/1.1
Authorization: Bearer {token}
Content-Type: application/json

{
  "aiActionId": "action-uuid",
  "approved": true
}
```

---

### **6. Admin Controller** (`/api/admin`)

*(للمسؤولين فقط)*

#### **GET** `/users`
الحصول على قائمة المستخدمين

#### **POST** `/users/{id}/roles`
تعيين الأدوار للمستخدم

#### **GET** `/system/logs`
الحصول على السجلات النظامية

---

### **7. System Defaults Controller** (`/api/v1.0/system-defaults`)

#### **GET** `/critical` (Admin Only)
الحصول على الإعدادات الحرجة

---

### **8. Trading Levels Controller** (`/api/trading-levels`)

#### **GET** `/`
الحصول على مستويات التداول المتاحة

#### **POST** `/activate`
تفعيل مستوى تداول

---

## 📦 Data Transfer Objects

### **Authentication DTOs**

#### **LoginRequest**
```csharp
{
  "email": "string",           // مطلوب، صيغة بريد إلكتروني صحيحة
  "password": "string",        // مطلوب، 8 أحرف على الأقل
  "rememberMe": boolean       // اختياري، الافتراضي = false
}
```

#### **RegisterRequest**
```csharp
{
  "email": "string",           // مطلوب
  "password": "string",        // مطلوب، يجب أن يحتوي على أحرف كبيرة وصغيرة وأرقام ورموز
  "confirmPassword": "string", // مطلوب
  "firstName": "string",       // مطلوب
  "lastName": "string",        // مطلوب
  "phoneNumber": "string",     // اختياري
  "acceptTerms": boolean       // مطلوب
}
```

#### **LoginResponse**
```json
{
  "success": boolean,
  "token": "string",           // JWT Token
  "refreshToken": "string",
  "expiresAt": "datetime",
  "user": {
    "id": "string",
    "email": "string",
    "firstName": "string",
    "lastName": "string",
    "roles": ["string"]
  },
  "message": "string"
}
```

#### **RefreshTokenRequest**
```csharp
{
  "refreshToken": "string"     // مطلوب
}
```

#### **ChangePasswordRequest**
```csharp
{
  "currentPassword": "string",
  "newPassword": "string",
  "confirmNewPassword": "string"
}
```

---

### **Trading DTOs**

#### **CreateOrderRequestDto**
```csharp
{
  "symbol": "string",          // رمز السهم (مثل: AAPL)
  "orderType": "string",       // Buy أو Sell
  "quantity": decimal,         // الكمية
  "price": decimal,            // السعر
  "orderStrategy": "string",   // Market, Limit, Stop
  "leverage": decimal          // الرافعة المالية (1.0 = بدون رافعة)
}
```

#### **OrderDto**
```csharp
{
  "id": "guid",
  "type": "string",            // Buy أو Sell
  "status": "string",          // Pending, Executed, Cancelled
  "price": decimal,
  "quantity": decimal,
  "createdAt": "datetime",
  "executedAt": "datetime?"
}
```

#### **PositionDto**
```csharp
{
  "id": "guid",
  "symbol": "string",
  "quantity": decimal,
  "averagePrice": decimal,
  "currentPrice": decimal,
  "pnl": decimal,              // الربح/الخسارة
  "pnlPercent": decimal,
  "openedAt": "datetime"
}
```

#### **PortfolioDto**
```csharp
{
  "totalValue": decimal,
  "availableBalance": decimal,
  "totalPnL": decimal,
  "totalProfitLoss": decimal,
  "positions": [PositionDto],
  "cash": decimal
}
```

#### **TradeDto**
```csharp
{
  "id": "guid",
  "symbol": "string",
  "type": "string",            // Buy أو Sell
  "quantity": decimal,
  "executionPrice": decimal,
  "commission": decimal,
  "executedAt": "datetime"
}
```

---

### **Risk DTOs**

#### **OrderValidationRequest**
```csharp
{
  "accountId": "guid",
  "orderSize": decimal,
  "maxRiskPercent": decimal
}
```

---

### **AI DTOs**

#### **MarketDataRequest**
```csharp
{
  "symbol": "string",
  "marketData": {
    "open": decimal,
    "high": decimal,
    "low": decimal,
    "close": decimal,
    "volume": long
  }
}
```

#### **EvaluateSignalRequest**
```csharp
{
  "symbol": "string",
  "signalType": "string",      // BUY, SELL, HOLD
  "confidence": decimal,       // 0.0 - 1.0
  "technicalIndicators": {}
}
```

---

## 🏪 Models & Entities

### **Core Entities**

#### **User Entity**
```csharp
Guid Id
string Email
string PasswordHash
string FirstName
string LastName
string? PhoneNumber
UserRole Role
bool IsActive
DateTime CreatedAt
DateTime? UpdatedAt
ICollection<Account> Accounts
```

#### **Account Entity**
```csharp
Guid Id
Guid UserId
string AccountName
decimal Balance
decimal AvailableBalance
decimal MarginUsed
decimal Leverage
AccountStatus Status
DateTime CreatedAt
DateTime? UpdatedAt
ICollection<Position> Positions
ICollection<Trade> Trades
ICollection<Order> Orders
```

#### **Order Entity**
```csharp
Guid Id
Guid AccountId
string Symbol
OrderType Type                 // Buy أو Sell
OrderStatus Status
decimal Price
decimal Quantity
decimal Commission
DateTime CreatedAt
DateTime? ExecutedAt
string? Notes
```

#### **Position Entity**
```csharp
Guid Id
Guid AccountId
string Symbol
decimal Quantity
decimal AveragePrice
decimal CurrentPrice
decimal PnL
DateTime OpenedAt
DateTime? ClosedAt
ICollection<Trade> Trades
```

#### **Trade Entity**
```csharp
Guid Id
Guid AccountId
Guid OrderId
string Symbol
TradeType Type
decimal Quantity
decimal ExecutionPrice
decimal Commission
decimal PnL
DateTime ExecutedAt
string? Notes
```

---

## 🔒 الموارد والخدمات

### **Services**

#### **IAuthenticationService**
```csharp
// تسجيل دخول المستخدم
Task<AuthResult> LoginAsync(string email, string password)

// تسجيل مستخدم جديد
Task<AuthResult> RegisterAsync(string email, string password, string firstName, string lastName)

// تحديث الـ Token
Task<AuthResult> RefreshTokenAsync(string refreshToken)

// التحقق من الـ Token
Task<TokenValidation> ValidateTokenAsync(string token)

// تسجيل خروج
Task LogoutAsync(string userId)
```

#### **ITradingService**
```csharp
// إنشاء أمر
Task<Order> CreateOrderAsync(CreateOrderRequestDto request, Guid accountId)

// الحصول على الأوامر
Task<PaginatedResult<OrderDto>> GetOrdersAsync(Guid accountId, PaginationRequest pagination)

// الحصول على الأمر
Task<OrderDto> GetOrderAsync(Guid orderId)

// إلغاء الأمر
Task CancelOrderAsync(Guid orderId)

// الحصول على المراكز
Task<List<PositionDto>> GetPositionsAsync(Guid accountId)

// الحصول على المحفظة
Task<PortfolioDto> GetPortfolioAsync(Guid accountId)
```

#### **IRiskService**
```csharp
// التحقق من صحة الأمر
Task<ValidationResult> ValidateOrderAsync(OrderValidationRequest request)

// الحصول على حدود المخاطر
Task<RiskLimits> GetRiskLimitsAsync(Guid accountId)

// تقييم مخاطر المحفظة
Task<PortfolioRiskAssessment> AssessPortfolioRiskAsync(Guid accountId)
```

#### **IAccountService**
```csharp
// الحصول على الرصيد
Task<decimal> GetBalanceAsync(Guid accountId)

// الإيداع
Task<DepositResult> DepositAsync(Guid accountId, decimal amount)

// السحب
Task<WithdrawalResult> WithdrawAsync(Guid accountId, decimal amount)

// الحصول على تفاصيل الحساب
Task<AccountDetailsDto> GetAccountDetailsAsync(Guid accountId)
```

#### **IAiService**
```csharp
// التنبؤ بالإشارات
Task<PredictionResult> PredictSignalAsync(MarketDataRequest request)

// استخراج الميزات
Task<FeatureExtractionResult> ExtractFeaturesAsync(MarketDataRequest request)

// الحصول على حالة النموذج
Task<ModelStatus> GetModelStatusAsync()

// الموافقة على إجراء
Task ApproveActionAsync(ApproveAiActionCommand command)
```

#### **ICacheService**
```csharp
// الحصول على القيمة من الكاش
Task<T?> GetAsync<T>(string key)

// حفظ في الكاش
Task SetAsync<T>(string key, T value, TimeSpan? expiration = null)

// حذف من الكاش
Task RemoveAsync(string key)

// مسح جميع الكاش
Task ClearAsync()
```

---

## 🔐 الترخيص والأمان

### **Authentication**

جميع الـ endpoints (ما عدا Auth و LoadTest) تتطلب JWT Token:

```http
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### **Token Expiration**

- **Access Token**: ينتهي بعد 1 ساعة
- **Refresh Token**: ينتهي بعد 7 أيام

### **Roles**

- `Admin`: جميع الصلاحيات
- `Trader`: صلاحيات التداول
- `Viewer`: عرض فقط (بدون تداول)

### **Authorization Examples**

```csharp
// التحقق من الترخيص
[Authorize]
public async Task<IActionResult> GetOrders() { }

// التحقق من دور معين
[Authorize(Roles = "Admin,Trader")]
public async Task<IActionResult> CreateOrder() { }

// السماح بدون ترخيص
[AllowAnonymous]
public async Task<IActionResult> GetPublicData() { }
```

---

## ⚠️ معالجة الأخطاء

### **Standard Error Response**

```json
{
  "statusCode": 400,
  "message": "Invalid request",
  "errors": {
    "email": ["Email is required"],
    "password": ["Password must be at least 8 characters"]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### **Common HTTP Status Codes**

| الكود | المعنى |
|------|--------|
| 200 | OK - نجح الطلب |
| 201 | Created - تم إنشاء المورد |
| 400 | Bad Request - طلب غير صحيح |
| 401 | Unauthorized - بدون ترخيص |
| 403 | Forbidden - ممنوع |
| 404 | Not Found - المورد غير موجود |
| 409 | Conflict - تضارب في البيانات |
| 429 | Too Many Requests - عدد الطلبات كثير |
| 500 | Internal Server Error - خطأ في السيرفر |

### **Validation Errors**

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
      "Password must be at least 8 characters long",
      "Password must contain at least one uppercase letter"
    ]
  }
}
```

---

## 💡 أمثلة الاستخدام

### **JavaScript/TypeScript Frontend**

#### **تسجيل دخول**
```typescript
// إرسال طلب تسجيل دخول
const response = await fetch('https://api.tadaol.com/api/v1.0/auth/login', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json'
  },
  body: JSON.stringify({
    email: 'user@example.com',
    password: 'SecurePass123!'
  })
});

const data = await response.json();
if (data.success) {
  // حفظ الـ Token
  localStorage.setItem('token', data.token);
  localStorage.setItem('refreshToken', data.refreshToken);
}
```

#### **إنشاء أمر تداول**
```typescript
const token = localStorage.getItem('token');

const response = await fetch('https://api.tadaol.com/api/trading/create-order', {
  method: 'POST',
  headers: {
    'Content-Type': 'application/json',
    'Authorization': `Bearer ${token}`
  },
  body: JSON.stringify({
    symbol: 'AAPL',
    orderType: 'Buy',
    quantity: 100,
    price: 150.50,
    orderStrategy: 'Market',
    leverage: 1.0
  })
});

const order = await response.json();
console.log('تم إنشاء الأمر:', order);
```

#### **الحصول على الأوامر (مع Pagination)**
```typescript
const token = localStorage.getItem('token');

const response = await fetch(
  'https://api.tadaol.com/api/trading/orders?pageNumber=1&pageSize=10',
  {
    headers: {
      'Authorization': `Bearer ${token}`
    }
  }
);

const data = await response.json();
console.log('الأوامر:', data.items);
console.log('الصفحة:', data.pageNumber);
console.log('المجموع:', data.totalItems);
```

#### **الحصول على المحفظة**
```typescript
const token = localStorage.getItem('token');

const response = await fetch('https://api.tadaol.com/api/trading/portfolio', {
  headers: {
    'Authorization': `Bearer ${token}`
  }
});

const portfolio = await response.json();
console.log('القيمة الإجمالية:', portfolio.totalValue);
console.log('الرصيد المتاح:', portfolio.availableBalance);
console.log('المراكز:', portfolio.positions);
```

### **React Hook Example**

```typescript
// Hook لتسجيل الدخول
function useLogin() {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const login = async (email: string, password: string) => {
    setLoading(true);
    setError(null);
    
    try {
      const response = await fetch('/api/v1.0/auth/login', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ email, password })
      });

      if (!response.ok) {
        throw new Error('Login failed');
      }

      const data = await response.json();
      localStorage.setItem('token', data.token);
      return data;
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Unknown error');
      throw err;
    } finally {
      setLoading(false);
    }
  };

  return { login, loading, error };
}
```

### **Axios Instance**

```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: 'https://api.tadaol.com',
  headers: {
    'Content-Type': 'application/json'
  }
});

// Interceptor لإضافة الـ Token
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// استخدام
export const authAPI = {
  login: (email: string, password: string) =>
    api.post('/api/v1.0/auth/login', { email, password }),
  
  register: (data: RegisterRequest) =>
    api.post('/api/v1.0/auth/register', data)
};

export const tradingAPI = {
  createOrder: (data: CreateOrderRequestDto) =>
    api.post('/api/trading/create-order', data),
  
  getOrders: (pageNumber: number = 1, pageSize: number = 10) =>
    api.get('/api/trading/orders', { params: { pageNumber, pageSize } }),
  
  getPortfolio: () =>
    api.get('/api/trading/portfolio')
};
```

### **Error Handling**

```typescript
async function handleApiCall<T>(apiCall: Promise<T>): Promise<T> {
  try {
    return await apiCall;
  } catch (error) {
    if (axios.isAxiosError(error)) {
      if (error.response?.status === 401) {
        // Token expired - refresh or redirect to login
        await refreshToken();
      } else if (error.response?.status === 403) {
        // Access denied
        console.error('Access denied');
      } else if (error.response?.data?.errors) {
        // Validation errors
        console.error('Validation errors:', error.response.data.errors);
      }
    }
    throw error;
  }
}
```

---

## 📊 Performance & Caching

### **Cache Strategy**

| المورد | مدة الكاش | الإبطال |
|-------|---------|-------|
| User Data | 1 ساعة | عند التحديث |
| Account Balance | 5 دقائق | عند إيداع/سحب |
| Orders | 2 دقيقة | عند إنشاء/حذف |
| Market Data | 1 دقيقة | كل دقيقة |
| System Config | 24 ساعة | عند التحديث |

---

## 🔍 API Testing

### **جدول سريع للاختبار**

```bash
# تسجيل دخول
curl -X POST http://localhost:5000/api/v1.0/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"SecurePass123!"}'

# إنشاء أمر
curl -X POST http://localhost:5000/api/trading/create-order \
  -H "Authorization: Bearer {token}" \
  -H "Content-Type: application/json" \
  -d '{"symbol":"AAPL","orderType":"Buy","quantity":100,"price":150.50}'

# الحصول على الأوامر
curl -X GET 'http://localhost:5000/api/trading/orders?pageNumber=1&pageSize=10' \
  -H "Authorization: Bearer {token}"
```

---

## 📞 الدعم والمساعدة

- **الوثائق الكاملة**: `/docs/README.md`
- **Swagger UI**: `http://localhost:5000/swagger`
- **OpenAPI Spec**: `http://localhost:5000/swagger/v1/swagger.json`
- **الأخطاء الشائعة**: `/docs/TROUBLESHOOTING.md`

---

## ✅ Checklist للمطورين الأماميين

### قبل البدء:
- [ ] فهم البنية المعمارية
- [ ] معرفة جميع Endpoints
- [ ] فهم نظام الـ DTOs
- [ ] معرفة آلية الـ Authentication

### أثناء التطوير:
- [ ] استخدام الـ Token للطلبات المحمية
- [ ] معالجة الأخطاء بشكل صحيح
- [ ] تطبيق Pagination عند الحاجة
- [ ] استخدام الـ Cache حيث يكون مناسباً

### قبل الإطلاق:
- [ ] اختبار جميع Endpoints
- [ ] معالجة جميع حالات الخطأ
- [ ] التحقق من الأداء
- [ ] توثيق أي تغييرات

---

**آخر تحديث**: 22 نوفمبر 2025  
**الإصدار**: 1.0  
**الحالة**: ✅ جاهز للإنتاج

