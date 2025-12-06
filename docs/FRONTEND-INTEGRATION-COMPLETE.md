# 🎨 دليل الأمامية المتكامل - Frontend Integration Guide

> **آخر تحديث**: نوفمبر 2025 | **الحالة**: ✅ متكامل تماماً مع الخلفية

---

## 📋 جدول المحتويات

1. [البدء السريع (5 دقائق)](#البدء-السريع)
2. [هيكل المشروع](#هيكل-المشروع)
3. [الاتصال بالخلفية](#الاتصال-بالخلفية)
4. [الخدمات والـ APIs](#الخدمات-والـ-apis)
5. [معالجة الأخطاء](#معالجة-الأخطاء)
6. [أمثلة عملية](#أمثلة-عملية)
7. [التطوير والاختبار](#التطوير-والاختبار)

---

## 🚀 البدء السريع

### الخطوة 1: تثبيت المتطلبات

```bash
cd TadaolFrontend
npm install
```

### الخطوة 2: إعداد البيئة

```bash
# انسخ ملف البيئة
cp .env.example .env

# حرر الملف وأضف:
REACT_APP_API_URL=http://localhost:7001
REACT_APP_WS_URL=ws://localhost:7001/tradingHub
REACT_APP_API_TIMEOUT=30000
```

### الخطوة 3: تشغيل الخادم

```bash
# Terminal 1: تشغيل Backend
cd src/Tadaol.API
dotnet run --urls="http://localhost:7001"

# Terminal 2: تشغيل Frontend
cd TadaolFrontend
npm start
```

### الخطوة 4: تحقق من الاتصال

```bash
# في المتصفح
open http://localhost:3000
```

✅ **جاهز للتطوير!**

---

## 📁 هيكل المشروع

```
TadaolFrontend/
├── public/
│   ├── index.html
│   └── favicon.ico
│
├── src/
│   ├── components/          # React Components
│   │   ├── Auth/
│   │   │   ├── LoginForm.tsx
│   │   │   ├── RegisterForm.tsx
│   │   │   └── ProtectedRoute.tsx
│   │   ├── Trading/
│   │   │   ├── OrderForm.tsx
│   │   │   ├── PositionsList.tsx
│   │   │   └── OrderHistory.tsx
│   │   ├── Dashboard/
│   │   │   ├── PortfolioCard.tsx
│   │   │   ├── PerformanceChart.tsx
│   │   │   └── RiskMetrics.tsx
│   │   ├── Layout/
│   │   │   ├── Header.tsx
│   │   │   ├── Sidebar.tsx
│   │   │   └── MainLayout.tsx
│   │   └── Common/
│   │       ├── Loading.tsx
│   │       └── ErrorBoundary.tsx
│   │
│   ├── pages/              # Page Components
│   │   ├── LoginPage.tsx
│   │   ├── DashboardPage.tsx
│   │   ├── TradingPage.tsx
│   │   ├── PortfolioPage.tsx
│   │   └── SettingsPage.tsx
│   │
│   ├── services/           # API Services
│   │   ├── apiService.ts            # Axios instance + interceptors
│   │   ├── websocketService.ts      # WebSocket connection
│   │   ├── authService.ts           # Authentication APIs
│   │   ├── tradingService.ts        # Trading APIs
│   │   ├── accountService.ts        # Account APIs
│   │   └── aiService.ts             # AI/ML APIs
│   │
│   ├── store/              # Redux Store
│   │   ├── index.ts
│   │   ├── authSlice.ts            # Auth state
│   │   ├── tradingSlice.ts         # Trading state
│   │   └── uiSlice.ts              # UI state
│   │
│   ├── hooks/              # Custom React Hooks
│   │   ├── useAuth.ts
│   │   ├── useApi.ts
│   │   └── useNotification.ts
│   │
│   ├── types/              # TypeScript Types
│   │   ├── index.ts
│   │   ├── auth.ts
│   │   ├── trading.ts
│   │   └── api.ts
│   │
│   ├── utils/              # Utility Functions
│   │   ├── constants.ts
│   │   ├── formatters.ts
│   │   └── validators.ts
│   │
│   ├── App.tsx             # Main App Component
│   ├── index.tsx           # Entry Point
│   └── index.css           # Global Styles
│
├── .env.example            # Environment template
├── .env                    # Environment variables (gitignored)
├── Dockerfile              # Docker configuration
├── package.json            # Dependencies
└── tsconfig.json           # TypeScript config
```

---

## 🔗 الاتصال بالخلفية

### 1. إعدادات الاتصال الأساسية

**ملف**: `src/services/apiService.ts`

```typescript
import axios from 'axios';

const api = axios.create({
  baseURL: process.env.REACT_APP_API_URL || 'http://localhost:7001',
  timeout: parseInt(process.env.REACT_APP_API_TIMEOUT || '30000'),
  headers: {
    'Content-Type': 'application/json',
  },
});

export default api;
```

### 2. Interceptors لـ Authentication

```typescript
// Add token to all requests
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Handle responses
api.interceptors.response.use(
  (response) => response,
  (error) => {
    if (error.response?.status === 401) {
      // Token expired - redirect to login
      localStorage.removeItem('token');
      window.location.href = '/login';
    }
    return Promise.reject(error);
  }
);
```

### 3. متغيرات البيئة

**ملف**: `.env`

```env
# API Configuration
REACT_APP_API_URL=http://localhost:7001
REACT_APP_WS_URL=ws://localhost:7001/tradingHub
REACT_APP_API_TIMEOUT=30000

# Features
REACT_APP_ENABLE_AI=true
REACT_APP_ENABLE_WEBSOCKET=true

# Environment
REACT_APP_ENV=development
```

---

## 🔌 الخدمات والـ APIs

### Authentication Service

```typescript
// src/services/authService.ts

export const authService = {
  // تسجيل دخول
  login: (email: string, password: string) =>
    api.post('/v1.0/auth/login', { email, password }),
  
  // تسجيل حساب جديد
  register: (userData: RegisterRequest) =>
    api.post('/v1.0/auth/register', userData),
  
  // تحديث Token
  refreshToken: (refreshToken: string) =>
    api.post('/v1.0/auth/refresh', { refreshToken }),
  
  // تسجيل الخروج
  logout: () => api.post('/v1.0/auth/logout'),
  
  // الحصول على بيانات المستخدم
  getProfile: () => api.get('/v1.0/auth/profile'),
  
  // التحقق من صحة Token
  validateToken: () => api.get('/v1.0/auth/validate-token'),
};
```

### Trading Service

```typescript
// src/services/tradingService.ts

export const tradingService = {
  // إنشاء أمر
  createOrder: (order: CreateOrderRequest) =>
    api.post('/trading/create-order', order),
  
  // الحصول على الأوامر
  getOrders: () => api.get('/trading/orders'),
  
  // الحصول على أمر محدد
  getOrder: (orderId: string) =>
    api.get(`/trading/orders/${orderId}`),
  
  // إلغاء أمر
  cancelOrder: (orderId: string) =>
    api.delete(`/trading/orders/${orderId}`),
  
  // الحصول على المراكز
  getPositions: () => api.get('/trading/positions'),
  
  // الحصول على البورتفوليو
  getPortfolio: () => api.get('/trading/portfolio'),
  
  // الحصول على السجل التاريخي
  getTrades: () => api.get('/trading/trades'),
};
```

### AI Service

```typescript
// src/services/aiService.ts

export const aiService = {
  // التنبؤ بإشارات التداول
  predictSignal: (data: PredictionRequest) =>
    api.post('/ai/predict', data),
  
  // استخراج الميزات
  extractFeatures: (data: any) =>
    api.post('/ai/features/extract', data),
  
  // الموافقة على الإجراء
  approveAction: (action: ActionApprovalRequest) =>
    api.post('/ai/approve-action', action),
  
  // حالة النموذج
  getModelStatus: () => api.get('/ai/models/status'),
};
```

### Account Service

```typescript
// src/services/accountService.ts

export const accountService = {
  // الحصول على الرصيد
  getBalance: (accountId: string) =>
    api.get(`/account/balance/${accountId}`),
  
  // معلومات الحساب
  getAccountInfo: (accountId: string) =>
    api.get(`/account/${accountId}`),
  
  // إيداع
  deposit: (amount: number, method: string) =>
    api.post('/account/deposit', { amount, method }),
  
  // سحب
  withdraw: (amount: number, method: string) =>
    api.post('/account/withdraw', { amount, method }),
};
```

---

## ⚠️ معالجة الأخطاء

### Error Handling Hook

```typescript
// src/hooks/useApi.ts

import { useState } from 'react';

export const useApi = (fn: () => Promise<any>) => {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [data, setData] = useState(null);

  const execute = async () => {
    try {
      setLoading(true);
      setError(null);
      const result = await fn();
      setData(result.data);
      return result.data;
    } catch (err: any) {
      const message = err.response?.data?.message || 
                      err.message || 
                      'حدث خطأ غير متوقع';
      setError(message);
      console.error('API Error:', err);
    } finally {
      setLoading(false);
    }
  };

  return { execute, loading, error, data };
};
```

### Common Error Handling Patterns

```typescript
// Pattern 1: في Component مباشرة
try {
  const response = await tradingService.createOrder(orderData);
  // التعامل مع النجاح
} catch (error: any) {
  const errorMessage = error.response?.data?.message || 'خطأ في الطلب';
  // عرض رسالة خطأ
}

// Pattern 2: استخدام Hook
const { execute, loading, error } = useApi(() =>
  tradingService.createOrder(orderData)
);

// Pattern 3: مع Redux
dispatch(createOrder(orderData))
  .unwrap()
  .catch(error => showNotification(error.message));
```

---

## 💡 أمثلة عملية

### مثال 1: تسجيل الدخول

```typescript
// pages/LoginPage.tsx
import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { authService } from '../services/authService';

export const LoginPage: React.FC = () => {
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      setLoading(true);
      const response = await authService.login(email, password);
      
      // حفظ Token
      localStorage.setItem('token', response.data.token);
      localStorage.setItem('refreshToken', response.data.refreshToken);
      
      // إعادة توجيه
      navigate('/dashboard');
    } catch (err: any) {
      setError(err.response?.data?.message || 'خطأ في تسجيل الدخول');
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="email"
        value={email}
        onChange={(e) => setEmail(e.target.value)}
        placeholder="البريد الإلكتروني"
      />
      <input
        type="password"
        value={password}
        onChange={(e) => setPassword(e.target.value)}
        placeholder="كلمة المرور"
      />
      {error && <div className="error">{error}</div>}
      <button type="submit" disabled={loading}>
        {loading ? 'جاري التحميل...' : 'تسجيل الدخول'}
      </button>
    </form>
  );
};
```

### مثال 2: إنشاء أمر

```typescript
// components/Trading/OrderForm.tsx
import React, { useState } from 'react';
import { tradingService } from '../../services/tradingService';

export const OrderForm: React.FC = () => {
  const [formData, setFormData] = useState({
    symbol: '',
    side: 'BUY',
    quantity: 1,
    price: 0,
  });
  const [loading, setLoading] = useState(false);
  const [message, setMessage] = useState('');

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      setLoading(true);
      const response = await tradingService.createOrder(formData);
      setMessage('تم إنشاء الأمر بنجاح: ' + response.data.orderId);
      // إعادة تعيين النموذج
      setFormData({ symbol: '', side: 'BUY', quantity: 1, price: 0 });
    } catch (error: any) {
      setMessage('خطأ: ' + (error.response?.data?.message || error.message));
    } finally {
      setLoading(false);
    }
  };

  return (
    <form onSubmit={handleSubmit}>
      <input
        type="text"
        value={formData.symbol}
        onChange={(e) => setFormData({...formData, symbol: e.target.value})}
        placeholder="الرمز (مثل: BTCUSDT)"
      />
      <select value={formData.side} 
              onChange={(e) => setFormData({...formData, side: e.target.value})}>
        <option value="BUY">شراء</option>
        <option value="SELL">بيع</option>
      </select>
      <input
        type="number"
        value={formData.quantity}
        onChange={(e) => setFormData({...formData, quantity: parseFloat(e.target.value)})}
        placeholder="الكمية"
      />
      <input
        type="number"
        value={formData.price}
        onChange={(e) => setFormData({...formData, price: parseFloat(e.target.value)})}
        placeholder="السعر"
      />
      <button type="submit" disabled={loading}>
        {loading ? 'جاري الإرسال...' : 'إنشاء أمر'}
      </button>
      {message && <div className="message">{message}</div>}
    </form>
  );
};
```

### مثال 3: الحصول على البيانات مع useEffect

```typescript
// components/Dashboard/PortfolioCard.tsx
import React, { useEffect, useState } from 'react';
import { tradingService } from '../../services/tradingService';

export const PortfolioCard: React.FC = () => {
  const [portfolio, setPortfolio] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  useEffect(() => {
    const fetchPortfolio = async () => {
      try {
        const response = await tradingService.getPortfolio();
        setPortfolio(response.data);
      } catch (err: any) {
        setError(err.response?.data?.message || 'خطأ في تحميل البيانات');
      } finally {
        setLoading(false);
      }
    };

    fetchPortfolio();
    
    // تحديث البيانات كل 30 ثانية
    const interval = setInterval(fetchPortfolio, 30000);
    return () => clearInterval(interval);
  }, []);

  if (loading) return <div>جاري التحميل...</div>;
  if (error) return <div className="error">{error}</div>;

  return (
    <div className="portfolio-card">
      <h2>البورتفوليو</h2>
      <p>الرصيد: {portfolio?.balance}</p>
      <p>العملات: {portfolio?.cryptoCount}</p>
    </div>
  );
};
```

---

## 🧪 التطوير والاختبار

### تشغيل الاختبارات

```bash
# جميع الاختبارات
npm test

# مع Coverage
npm test -- --coverage

# اختبار ملف محدد
npm test LoginPage.test.tsx
```

### مثال على Unit Test

```typescript
// src/components/Auth/LoginForm.test.tsx
import { render, screen, fireEvent } from '@testing-library/react';
import { LoginPage } from '../LoginPage';

describe('LoginPage', () => {
  it('should render login form', () => {
    render(<LoginPage />);
    expect(screen.getByPlaceholderText('البريد الإلكتروني')).toBeInTheDocument();
  });

  it('should submit form with credentials', async () => {
    render(<LoginPage />);
    
    fireEvent.change(screen.getByPlaceholderText('البريد الإلكتروني'), {
      target: { value: 'test@example.com' },
    });
    fireEvent.change(screen.getByPlaceholderText('كلمة المرور'), {
      target: { value: 'password123' },
    });
    
    fireEvent.click(screen.getByText('تسجيل الدخول'));
    
    // التحقق من استدعاء API
  });
});
```

---

## 🚀 نصائح الأداء

1. **استخدم React.memo للـ Components الثقيلة**
   ```typescript
   export const PortfolioCard = React.memo(() => {...});
   ```

2. **استخدم useCallback للـ Functions**
   ```typescript
   const handleUpdate = useCallback(() => {...}, [dependencies]);
   ```

3. **استخدم Redux للـ Global State**
   ```typescript
   const portfolio = useSelector(state => state.portfolio);
   ```

4. **Code Splitting**
   ```typescript
   const Dashboard = React.lazy(() => import('./Dashboard'));
   ```

---

## 📞 الدعم والمساعدة

- **API Documentation**: `docs/BACKEND-DOCUMENTATION-COMPLETE.md`
- **Data Models**: `docs/DATA-MODELS-REFERENCE.md`
- **Error Handling**: `docs/ERROR-HANDLING-GUIDE.md`
- **Swagger UI**: http://localhost:7001/swagger

---

## ✅ Checklist قبل النشر

- [ ] تم اختبار جميع الـ Endpoints
- [ ] تم معالجة جميع Error Cases
- [ ] تم تحديث Environment Variables
- [ ] تم اختبار الأداء
- [ ] تم توثيق الـ Functions الجديدة
- [ ] تم تشغيل الاختبارات التلقائية

---

**🎉 الآن أنت مستعد لتطوير الأمامية بثقة!**

*آخر تحديث: نوفمبر 2025*
