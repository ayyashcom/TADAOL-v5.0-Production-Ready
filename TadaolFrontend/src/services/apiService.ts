import axios, { AxiosError, InternalAxiosRequestConfig } from 'axios';

// Enhanced API configuration with better error handling
const api = axios.create({
  baseURL: 'http://localhost:7001/api', // Fixed: HTTP instead of HTTPS
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Flag to prevent multiple refresh attempts
let isRefreshing = false;
let failedQueue: any[] = [];

// Process queued requests after successful refresh
const processQueue = (error: any, token: string | null = null) => {
  failedQueue.forEach((prom) => {
    if (error) {
      prom.reject(error);
    } else {
      prom.resolve(token);
    }
  });
  
  failedQueue = [];
};

// Request interceptor for authentication
api.interceptors.request.use((config) => {
  const token = localStorage.getItem('token');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// Enhanced response interceptor with automatic token refresh
api.interceptors.response.use(
  (response) => response,
  async (error: AxiosError) => {
    const originalRequest = error.config as InternalAxiosRequestConfig;
    
    console.error('API Error:', error.response?.data || error.message);
    
    // Handle authentication errors with automatic refresh
    if (error.response?.status === 401 && originalRequest) {
      // If already refreshing, add to queue
      if (isRefreshing) {
        return new Promise((resolve, reject) => {
          failedQueue.push({ resolve, reject });
        }).then((token) => {
          if (originalRequest.headers) {
            originalRequest.headers.Authorization = `Bearer ${token}`;
          }
          return api(originalRequest);
        }).catch((err) => {
          return Promise.reject(err);
        });
      }

      // Start refresh process
      isRefreshing = true;
      
      try {
        const refreshToken = localStorage.getItem('refreshToken');
        
        if (!refreshToken) {
          throw new Error('No refresh token available');
        }

        // Call refresh endpoint
        const refreshResponse = await axios.post('http://localhost:7001/api/v1.0/auth/refresh', {
          refreshToken: refreshToken
        });

        const { token, refreshToken: newRefreshToken, expiresAt } = refreshResponse.data;
        
        if (token && newRefreshToken) {
          // Update tokens in localStorage
          localStorage.setItem('token', token);
          localStorage.setItem('refreshToken', newRefreshToken);
          localStorage.setItem('tokenExpiresAt', expiresAt);
          
          // Update authorization header for original request
          if (originalRequest.headers) {
            originalRequest.headers.Authorization = `Bearer ${token}`;
          }
          
          // Process queued requests
          processQueue(null, token);
          
          // Retry original request
          return api(originalRequest);
        } else {
          throw new Error('Invalid refresh response');
        }
      } catch (refreshError) {
        console.error('Token refresh failed:', refreshError);
        
        // Clear tokens and redirect to login
        localStorage.removeItem('token');
        localStorage.removeItem('refreshToken');
        localStorage.removeItem('tokenExpiresAt');
        
        // Process queued requests with error
        processQueue(refreshError, null);
        
        // Redirect to login page
        if (window.location.pathname !== '/login') {
          window.location.href = '/login';
        }
        
        return Promise.reject(refreshError);
      } finally {
        isRefreshing = false;
      }
    }
    
    return Promise.reject(error);
  }
);

// Trading Service - Fixed routes to match backend
export const tradingService = {
  createOrder: (order: any) => api.post('/trading/create-order', order),
  getOrders: () => api.get('/trading/orders'),
  getPositions: () => api.get('/trading/positions'),
  getPortfolio: () => api.get('/trading/portfolio'),
  getTrades: () => api.get('/trading/trades'),
  evaluateSignal: (signalData: any) => api.post('/trading/evaluate-signal', signalData),
  cancelOrder: (orderId: string) => api.delete(`/trading/orders/${orderId}`),
};

// AI Service - Fixed to match backend endpoints
export const aiService = {
  predictSignal: (data: any) => api.post('/ai/predict', data),
  extractFeatures: (data: any) => api.post('/ai/features/extract', data),
  approveAction: (actionData: any) => api.post('/ai/approve-action', actionData),
  getModelStatus: () => api.get('/ai/models/status'),
};

// Auth Service - Fixed to match versioned API
export const authService = {
  login: (credentials: any) => api.post('/v1.0/auth/login', credentials),
  register: (userData: any) => api.post('/v1.0/auth/register', userData),
  logout: () => api.post('/v1.0/auth/logout'),
  refreshToken: (refreshToken: string) => api.post('/v1.0/auth/refresh', { refreshToken }),
  validateToken: () => api.get('/v1.0/auth/validate-token'),
  getProfile: () => api.get('/v1.0/auth/profile'),
  requestPasswordReset: (email: string) => api.post('/v1.0/auth/password-reset/request', { email }),
  resetPassword: (token: string, newPassword: string) => api.post('/v1.0/auth/password-reset/confirm', { token, newPassword }),
  changePassword: (currentPassword: string, newPassword: string) => api.post('/v1.0/auth/change-password', { currentPassword, newPassword }),
  verifyEmail: (token: string) => api.post('/v1.0/auth/verify-email', { token }),
};

// Account Service
export const accountService = {
  getBalance: (accountId: string) => api.get(`/account/balance/${accountId}`),
  getAccountInfo: (accountId: string) => api.get(`/account/${accountId}`),
};

// Health Check
export const healthService = {
  check: () => api.get('/health'),
};

export default api;
