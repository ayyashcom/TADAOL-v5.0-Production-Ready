# 📋 Data Models & DTOs Reference
**دليل شامل لجميع نماذج البيانات المستخدمة في الـ API**

---

## 🔐 Authentication Models

### LoginRequest
```json
{
  "email": "user@example.com",      // مطلوب - صيغة بريد صحيحة
  "password": "SecurePass123!",      // مطلوب - 8 أحرف + حروف كبيرة + أرقام + رموز
  "rememberMe": true                 // اختياري - الافتراضي: false
}
```
**Validation Rules**:
- Email: Required, Valid email format
- Password: Min 8 chars, must include uppercase, lowercase, digit, special char

### RegisterRequest
```json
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
**Validation Rules**:
- All fields required except phoneNumber
- Password complexity same as LoginRequest
- FirstName/LastName: letters, spaces, hyphens, apostrophes only
- PhoneNumber: optional but must be valid format

### LoginResponse
```json
{
  "success": true,
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refreshToken": "refresh_token_value",
  "expiresAt": "2025-11-23T10:00:00Z",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "user@example.com",
    "firstName": "أحمد",
    "lastName": "محمد",
    "roles": ["Trader"]
  },
  "message": "Login successful"
}
```

### RegistrationResponse
```json
{
  "success": true,
  "token": "jwt_token",
  "refreshToken": "refresh_token",
  "expiresAt": "2025-11-23T10:00:00Z",
  "user": { /* AuthUserDto */ },
  "message": "Registration successful"
}
```

### RefreshTokenRequest
```json
{
  "refreshToken": "existing_refresh_token"
}
```

### ChangePasswordRequest
```json
{
  "currentPassword": "OldPass123!",
  "newPassword": "NewPass123!",
  "confirmNewPassword": "NewPass123!"
}
```

### PasswordResetRequest
```json
{
  "email": "user@example.com"
}
```

### PasswordResetConfirmationRequest
```json
{
  "token": "reset_token_from_email",
  "newPassword": "NewPass123!",
  "confirmPassword": "NewPass123!"
}
```

### EmailVerificationRequest
```json
{
  "token": "verification_token_from_email"
}
```

### TokenValidationResponse
```json
{
  "valid": true,
  "user": { /* AuthUserDto */ },
  "expiresAt": "2025-11-23T10:00:00Z"
}
```

### AuthUserDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "email": "user@example.com",
  "firstName": "أحمد",
  "lastName": "محمد",
  "roles": ["Trader"],
  "isActive": true,
  "createdAt": "2025-11-01T10:00:00Z"
}
```

---

## 💰 Trading Models

### CreateOrderRequestDto
```json
{
  "symbol": "AAPL",                  // رمز السهم (AAPL, MSFT, إلخ)
  "orderType": "Buy",                // Buy أو Sell
  "quantity": 100,                   // الكمية (يجب أن تكون > 0)
  "price": 150.50,                   // السعر (يجب أن تكون > 0)
  "orderStrategy": "Market",         // Market, Limit, Stop
  "leverage": 1.0                    // الرافعة المالية (1.0 = بدون رافعة)
}
```
**Validation Rules**:
- Symbol: Required, 1-10 characters
- OrderType: "Buy" or "Sell"
- Quantity: Required, > 0, max 1,000,000
- Price: Required, > 0, max decimal(18,2)
- OrderStrategy: "Market", "Limit", or "Stop"
- Leverage: 1.0 to 50.0

### OrderDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "type": "Buy",
  "status": "Executed",              // Pending, Executed, Cancelled, PartiallyFilled
  "price": 150.50,
  "quantity": 100,
  "createdAt": "2025-11-22T10:00:00Z",
  "executedAt": "2025-11-22T10:05:00Z"
}
```

### PositionDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "symbol": "AAPL",
  "quantity": 100,
  "averagePrice": 150.25,
  "currentPrice": 155.50,
  "pnl": 525.00,                     // الربح/الخسارة بالقيمة
  "pnlPercent": 3.50,                // النسبة المئوية للربح/الخسارة
  "openedAt": "2025-11-20T10:00:00Z",
  "closedAt": null
}
```

### PortfolioDto
```json
{
  "totalValue": 50000.00,            // القيمة الإجمالية
  "availableBalance": 25000.00,      // الرصيد المتاح للتداول
  "totalPnL": 5000.00,               // إجمالي الربح/الخسارة
  "totalProfitLoss": 10.5,           // نسبة العائد
  "cash": 25000.00,                  // النقد المتاح
  "positions": [                      // المراكز المفتوحة
    { /* PositionDto */ }
  ],
  "accountCurrency": "USD"
}
```

### TradeDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "symbol": "AAPL",
  "type": "Buy",                     // Buy أو Sell
  "quantity": 100,
  "executionPrice": 150.50,
  "commission": 5.00,
  "executedAt": "2025-11-22T10:00:00Z",
  "pnl": 525.00                      // الربح/الخسارة
}
```

### GetOrdersQuery
```json
// Request (Query Parameters)
{
  "pageNumber": 1,
  "pageSize": 10,
  "status": "Executed",              // اختياري
  "symbol": "AAPL",                  // اختياري
  "startDate": "2025-11-01",         // اختياري
  "endDate": "2025-11-30"            // اختياري
}

// Response
{
  "items": [ /* OrderDto[] */ ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 50,
  "totalPages": 5,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

---

## 💳 Account Models

### AccountDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "userId": "550e8400-e29b-41d4-a716-446655440001",
  "accountName": "حسابي الأول",
  "balance": 50000.00,
  "availableBalance": 25000.00,
  "marginUsed": 10000.00,
  "leverage": 2.0,
  "status": "Active",                // Active, Suspended, Closed
  "createdAt": "2025-11-01T10:00:00Z",
  "updatedAt": "2025-11-22T10:00:00Z"
}
```

### DepositRequest
```json
{
  "amount": 1000.00,
  "paymentMethod": "BankTransfer",   // BankTransfer, CreditCard, Wallet
  "currency": "USD"
}
```

### WithdrawalRequest
```json
{
  "amount": 500.00,
  "bankDetails": {
    "bankName": "البنك الأهلي",
    "accountNumber": "1234567890",
    "accountHolder": "أحمد محمد"
  },
  "currency": "USD"
}
```

### DepositResponse / WithdrawalResponse
```json
{
  "success": true,
  "transactionId": "TXN-2025-001",
  "amount": 1000.00,
  "newBalance": 51000.00,
  "status": "Pending",               // Pending, Completed, Failed
  "timestamp": "2025-11-22T10:00:00Z"
}
```

---

## ⚠️ Risk Management Models

### OrderValidationRequest
```json
{
  "accountId": "550e8400-e29b-41d4-a716-446655440000",
  "orderSize": 100,
  "maxRiskPercent": 2.0              // الحد الأقصى للمخاطرة (2%)
}
```

### OrderValidationResponse
```json
{
  "isValid": true,
  "message": "Order is valid",
  "riskLevel": "Low",                // Low, Medium, High, Critical
  "riskPercent": 1.5,
  "warnings": []
}
```

### RiskLimitsDto
```json
{
  "dailyLossLimit": 1000.00,         // الحد الأقصى للخسارة اليومية
  "weeklyLossLimit": 5000.00,        // الحد الأقصى للخسارة الأسبوعية
  "monthlyLossLimit": 20000.00,      // الحد الأقصى للخسارة الشهرية
  "maxPositionSize": 100000.00,      // الحد الأقصى لحجم المركز
  "maxLeverage": 50.0,               // الحد الأقصى للرافعة المالية
  "requiredMargin": 5000.00          // الهامش المطلوب
}
```

### PortfolioRiskAssessmentDto
```json
{
  "totalRisk": 5000.00,
  "riskPercent": 10.5,               // نسبة المخاطرة من إجمالي المحفظة
  "riskLevel": "Medium",             // Low, Medium, High
  "positions": [
    {
      "symbol": "AAPL",
      "riskContribution": 2500.00,
      "riskPercent": 50.0
    }
  ],
  "recommendations": [
    "عليك تقليل حجم المركز في AAPL"
  ]
}
```

---

## 🤖 AI & Prediction Models

### MarketDataRequest
```json
{
  "symbol": "AAPL",
  "timeframe": "1H",                 // 1M, 5M, 15M, 1H, 4H, 1D
  "marketData": {
    "open": 150.00,
    "high": 155.50,
    "low": 149.75,
    "close": 154.25,
    "volume": 50000000
  },
  "indicators": {
    "rsi": 65.5,
    "macd": 0.5,
    "bollingerBands": {
      "upper": 156.0,
      "middle": 152.5,
      "lower": 149.0
    }
  }
}
```

### EvaluateSignalRequest
```json
{
  "symbol": "AAPL",
  "signalType": "BUY",               // BUY, SELL, HOLD
  "confidence": 0.95,                // 0.0 - 1.0
  "technicalIndicators": {
    "rsi": 65.5,
    "macd": 0.5,
    "trend": "Uptrend"
  },
  "timeframe": "1H"
}
```

### PredictionResultDto
```json
{
  "symbol": "AAPL",
  "predictedDirection": "UP",        // UP, DOWN, NEUTRAL
  "confidence": 0.87,                // 0.0 - 1.0
  "targetPrice": 158.50,
  "stopLoss": 148.00,
  "takeProfit": 162.00,
  "timeframe": "1H",
  "generatedAt": "2025-11-22T10:00:00Z",
  "expiresAt": "2025-11-22T11:00:00Z"
}
```

### FeatureExtractionResult
```json
{
  "symbol": "AAPL",
  "features": {
    "momentum": 0.75,
    "volatility": 0.45,
    "trend_strength": 0.82,
    "support_level": 148.00,
    "resistance_level": 156.00
  },
  "extractedAt": "2025-11-22T10:00:00Z"
}
```

### ModelStatusDto
```json
{
  "models": [
    {
      "name": "SignalPredictor",
      "status": "Active",            // Active, Training, Failed
      "version": "1.0.0",
      "lastTrained": "2025-11-01T00:00:00Z",
      "accuracy": 0.87,              // 0.0 - 1.0
      "totalPredictions": 1000
    },
    {
      "name": "FeatureExtractor",
      "status": "Active",
      "version": "1.0.0",
      "lastTrained": "2025-11-01T00:00:00Z",
      "accuracy": 0.92,
      "totalExtractions": 5000
    }
  ],
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### ApproveAiActionCommand
```json
{
  "aiActionId": "action-uuid",
  "approved": true,                  // true = الموافقة، false = الرفض
  "reason": "Looks good"             // اختياري
}
```

---

## 📊 System Models

### SystemDefaultDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "key": "MAX_LEVERAGE",
  "value": "50",
  "type": "Decimal",                 // String, Decimal, Int, Boolean, DateTime
  "category": "Trading",
  "isRequired": true,
  "isEditable": false,
  "description": "الحد الأقصى للرافعة المالية",
  "createdAt": "2025-01-01T00:00:00Z",
  "updatedAt": "2025-11-22T10:00:00Z"
}
```

### TradeAuditDto
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "accountId": "550e8400-e29b-41d4-a716-446655440001",
  "orderId": "550e8400-e29b-41d4-a716-446655440002",
  "actionSource": "System",          // System, User, Admin
  "actionType": "RiskCheck",         // Create, Update, Delete, Execute, Cancel, RiskCheck
  "description": "تم تجاوز حد المخاطرة بنسبة 20%",
  "timestamp": "2025-11-22T10:00:00Z"
}
```

---

## 🔄 Pagination Models

### PaginationRequest
```json
{
  "pageNumber": 1,                   // 1-based indexing
  "pageSize": 10                     // 1-100 items
}
```

### PaginatedResult<T>
```json
{
  "items": [ /* T[] */ ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 50,
  "totalPages": 5,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

---

## ❌ Error Models

### ValidationErrorResponse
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
      "Password must be at least 8 characters long"
    ]
  },
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### NotFoundErrorResponse
```json
{
  "statusCode": 404,
  "message": "Order not found",
  "errorCode": "ORDER_NOT_FOUND",
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### UnauthorizedErrorResponse
```json
{
  "statusCode": 401,
  "message": "Unauthorized",
  "errorCode": "TOKEN_EXPIRED",
  "timestamp": "2025-11-22T10:00:00Z"
}
```

### ConflictErrorResponse
```json
{
  "statusCode": 409,
  "message": "Order already exists",
  "errorCode": "DUPLICATE_ORDER",
  "timestamp": "2025-11-22T10:00:00Z"
}
```

---

## 📋 Enum Values

### OrderType
```
Buy
Sell
```

### OrderStatus
```
Pending
Executed
PartiallyFilled
Cancelled
Rejected
Expired
```

### OrderStrategy
```
Market
Limit
Stop
StopLimit
Iceberg
Hidden
```

### UserRole
```
Admin
Trader
Viewer
```

### AccountStatus
```
Active
Suspended
Closed
Pending
```

### TradeType
```
Long
Short
```

### ActionSources
```
System
User
Admin
API
```

### RiskLevel
```
Low
Medium
High
Critical
```

---

## 💡 Type Definitions (TypeScript)

```typescript
// Authentication
type UserRole = 'Admin' | 'Trader' | 'Viewer';
type LoginResponse = {
  success: boolean;
  token: string;
  refreshToken: string;
  expiresAt: Date;
  user: AuthUserDto;
  message: string;
};

// Trading
type OrderType = 'Buy' | 'Sell';
type OrderStatus = 'Pending' | 'Executed' | 'PartiallyFilled' | 'Cancelled';
type OrderDto = {
  id: string;
  type: OrderType;
  status: OrderStatus;
  price: number;
  quantity: number;
  createdAt: Date;
  executedAt?: Date;
};

// Risk
type RiskLevel = 'Low' | 'Medium' | 'High' | 'Critical';
type ValidationResponse = {
  isValid: boolean;
  message: string;
  riskLevel: RiskLevel;
  warnings: string[];
};

// Pagination
type PaginatedResult<T> = {
  items: T[];
  pageNumber: number;
  pageSize: number;
  totalItems: number;
  totalPages: number;
  hasNextPage: boolean;
  hasPreviousPage: boolean;
};

// Errors
type ApiError = {
  statusCode: number;
  message: string;
  errors?: Record<string, string[]>;
  timestamp: Date;
};
```

---

## 🎯 Usage Examples

### Creating an Order
```json
POST /api/trading/create-order
{
  "symbol": "AAPL",
  "orderType": "Buy",
  "quantity": 100,
  "price": 150.50,
  "orderStrategy": "Market",
  "leverage": 1.0
}

Response:
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "type": "Buy",
  "status": "Pending",
  "price": 150.50,
  "quantity": 100,
  "createdAt": "2025-11-22T10:00:00Z",
  "executedAt": null
}
```

### Getting Paginated Orders
```json
GET /api/trading/orders?pageNumber=1&pageSize=10&status=Executed

Response:
{
  "items": [ /* OrderDto[] */ ],
  "pageNumber": 1,
  "pageSize": 10,
  "totalItems": 150,
  "totalPages": 15,
  "hasNextPage": true,
  "hasPreviousPage": false
}
```

### Validating an Order
```json
POST /api/v1.0/risk/validate
{
  "accountId": "550e8400-e29b-41d4-a716-446655440000",
  "orderSize": 100,
  "maxRiskPercent": 2.0
}

Response:
{
  "isValid": true,
  "message": "Order is valid",
  "riskLevel": "Low",
  "riskPercent": 1.5,
  "warnings": []
}
```

---

**آخر تحديث**: 22 نوفمبر 2025
**الإصدار**: 1.0

