import { createSlice, PayloadAction, createAsyncThunk } from '@reduxjs/toolkit';
import { tradingService, aiService } from '../services/apiService';

// Types matching backend DTOs
interface Order {
  id: string;
  symbol: string;
  type: string;
  side: string;
  quantity: number;
  price: number;
  status: string;
  createdAt: string;
  executedAt?: string;
}

interface Position {
  id: string;
  symbol: string;
  side: string;
  quantity: number;
  entryPrice: number;
  currentPrice: number;
  pnl: number;
  status: string;
}

interface Trade {
  id: string;
  orderId: string;
  symbol: string;
  side: string;
  quantity: number;
  price: number;
  fee: number;
  timestamp: string;
}

interface Portfolio {
  totalValue: number;
  availableBalance: number;
  totalPnL: number;
  totalProfitLoss: number;
  positions: Position[];
}

interface Signal {
  id: string;
  symbol: string;
  type: 'BUY' | 'SELL' | 'HOLD';
  confidence: number;
  timestamp: string;
  explanation?: string;
  features?: string[];
}

interface AiModel {
  name: string;
  status: string;
  version: string;
  lastTrained: string;
  accuracy: number;
}

interface CreateOrderRequest {
  symbol: string;
  side: 'BUY' | 'SELL';
  type: 'MARKET' | 'LIMIT';
  quantity: number;
  price?: number;
  requireApproval?: boolean;
}

interface TradingState {
  orders: Order[];
  positions: Position[];
  trades: Trade[];
  portfolio: Portfolio | null;
  signals: Signal[];
  aiModels: AiModel[];
  isLoading: boolean;
  error: string | null;
  lastUpdated: string | null;
}

const initialState: TradingState = {
  orders: [],
  positions: [],
  trades: [],
  portfolio: null,
  signals: [],
  aiModels: [],
  isLoading: false,
  error: null,
  lastUpdated: null,
};

// Async thunks for trading operations
export const fetchOrders = createAsyncThunk(
  'trading/fetchOrders',
  async (_, { rejectWithValue }) => {
    try {
      const response = await tradingService.getOrders();
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch orders');
    }
  }
);

export const createOrder = createAsyncThunk(
  'trading/createOrder',
  async (orderData: CreateOrderRequest, { rejectWithValue }) => {
    try {
      const response = await tradingService.createOrder(orderData);
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to create order');
    }
  }
);

export const cancelOrder = createAsyncThunk(
  'trading/cancelOrder',
  async (orderId: string, { rejectWithValue }) => {
    try {
      await tradingService.cancelOrder(orderId);
      return orderId;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to cancel order');
    }
  }
);

export const fetchPositions = createAsyncThunk(
  'trading/fetchPositions',
  async (_, { rejectWithValue }) => {
    try {
      const response = await tradingService.getPositions();
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch positions');
    }
  }
);

export const fetchPortfolio = createAsyncThunk(
  'trading/fetchPortfolio',
  async (_, { rejectWithValue }) => {
    try {
      const response = await tradingService.getPortfolio();
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch portfolio');
    }
  }
);

export const fetchTrades = createAsyncThunk(
  'trading/fetchTrades',
  async (_, { rejectWithValue }) => {
    try {
      const response = await tradingService.getTrades();
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch trades');
    }
  }
);

export const evaluateSignal = createAsyncThunk(
  'trading/evaluateSignal',
  async (signalData: { symbol: string; price: number; confidence: number }, { rejectWithValue }) => {
    try {
      const response = await tradingService.evaluateSignal(signalData);
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to evaluate signal');
    }
  }
);

// AI Service thunks
export const predictAiSignal = createAsyncThunk(
  'trading/predictAiSignal',
  async (marketData: { symbol: string; price: number; volume: number }, { rejectWithValue }) => {
    try {
      const response = await aiService.predictSignal(marketData);
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to predict signal');
    }
  }
);

export const extractFeatures = createAsyncThunk(
  'trading/extractFeatures',
  async (marketData: { symbol: string; price: number; volume: number }, { rejectWithValue }) => {
    try {
      const response = await aiService.extractFeatures(marketData);
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to extract features');
    }
  }
);

export const fetchAiModelStatus = createAsyncThunk(
  'trading/fetchAiModelStatus',
  async (_, { rejectWithValue }) => {
    try {
      const response = await aiService.getModelStatus();
      return response.data.models;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch AI model status');
    }
  }
);

export const approveAiAction = createAsyncThunk(
  'trading/approveAiAction',
  async (actionData: { aiActionId: string; approvedBy: string }, { rejectWithValue }) => {
    try {
      const response = await aiService.approveAction(actionData);
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to approve AI action');
    }
  }
);

export const tradingSlice = createSlice({
  name: 'trading',
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = null;
    },
    updateSignal: (state, action: PayloadAction<Signal[]>) => {
      state.signals = action.payload;
    },
    updatePositions: (state, action: PayloadAction<Position[]>) => {
      state.positions = action.payload;
      state.lastUpdated = new Date().toISOString();
    },
    addRealtimeOrder: (state, action: PayloadAction<Order>) => {
      const existingIndex = state.orders.findIndex(order => order.id === action.payload.id);
      if (existingIndex >= 0) {
        state.orders[existingIndex] = action.payload;
      } else {
        state.orders.unshift(action.payload);
      }
      state.lastUpdated = new Date().toISOString();
    },
    addRealtimeTrade: (state, action: PayloadAction<Trade>) => {
      state.trades.unshift(action.payload);
      state.lastUpdated = new Date().toISOString();
    },
    updatePortfolio: (state, action: PayloadAction<Portfolio>) => {
      state.portfolio = action.payload;
      state.lastUpdated = new Date().toISOString();
    },
  },
  extraReducers: (builder) => {
    // Fetch Orders
    builder
      .addCase(fetchOrders.pending, (state) => {
        state.isLoading = true;
        state.error = null;
      })
      .addCase(fetchOrders.fulfilled, (state, action) => {
        state.isLoading = false;
        state.orders = action.payload;
        state.error = null;
        state.lastUpdated = new Date().toISOString();
      })
      .addCase(fetchOrders.rejected, (state, action) => {
        state.isLoading = false;
        state.error = action.payload as string;
      });

    // Create Order
    builder
      .addCase(createOrder.pending, (state) => {
        state.isLoading = true;
        state.error = null;
      })
      .addCase(createOrder.fulfilled, (state, action) => {
        state.isLoading = false;
        state.orders.unshift(action.payload.orderId || action.payload);
        state.error = null;
        state.lastUpdated = new Date().toISOString();
      })
      .addCase(createOrder.rejected, (state, action) => {
        state.isLoading = false;
        state.error = action.payload as string;
      });

    // Cancel Order
    builder
      .addCase(cancelOrder.fulfilled, (state, action) => {
        const orderId = action.payload;
        const orderIndex = state.orders.findIndex(order => order.id === orderId);
        if (orderIndex >= 0) {
          state.orders[orderIndex].status = 'CANCELLED';
        }
        state.lastUpdated = new Date().toISOString();
      });

    // Fetch Positions
    builder
      .addCase(fetchPositions.pending, (state) => {
        state.isLoading = true;
        state.error = null;
      })
      .addCase(fetchPositions.fulfilled, (state, action) => {
        state.isLoading = false;
        state.positions = action.payload;
        state.error = null;
        state.lastUpdated = new Date().toISOString();
      })
      .addCase(fetchPositions.rejected, (state, action) => {
        state.isLoading = false;
        state.error = action.payload as string;
      });

    // Fetch Portfolio
    builder
      .addCase(fetchPortfolio.pending, (state) => {
        state.isLoading = true;
        state.error = null;
      })
      .addCase(fetchPortfolio.fulfilled, (state, action) => {
        state.isLoading = false;
        state.portfolio = action.payload;
        state.error = null;
        state.lastUpdated = new Date().toISOString();
      })
      .addCase(fetchPortfolio.rejected, (state, action) => {
        state.isLoading = false;
        state.error = action.payload as string;
      });

    // Fetch Trades
    builder
      .addCase(fetchTrades.fulfilled, (state, action) => {
        state.trades = action.payload;
        state.lastUpdated = new Date().toISOString();
      });

    // Evaluate Signal
    builder
      .addCase(evaluateSignal.fulfilled, (state, action) => {
        if (action.payload.signal && action.payload.signal !== 'HOLD') {
          state.signals.unshift({
            id: action.payload.aiActionId || Date.now().toString(),
            symbol: action.payload.symbol,
            type: action.payload.signal as 'BUY' | 'SELL',
            confidence: action.payload.confidence || 0,
            timestamp: action.payload.timestamp || new Date().toISOString(),
            explanation: action.payload.evaluation
          });
        }
        state.lastUpdated = new Date().toISOString();
      });

    // AI Predict Signal
    builder
      .addCase(predictAiSignal.pending, (state) => {
        state.isLoading = true;
        state.error = null;
      })
      .addCase(predictAiSignal.fulfilled, (state, action) => {
        state.isLoading = false;
        state.signals.unshift({
          id: Date.now().toString(),
          symbol: action.payload.symbol || 'UNKNOWN',
          type: action.payload.signal as 'BUY' | 'SELL' | 'HOLD',
          confidence: parseFloat(action.payload.confidence) || 0,
          timestamp: action.payload.timestamp || new Date().toISOString(),
          explanation: action.payload.explanation,
          features: action.payload.features
        });
        state.error = null;
        state.lastUpdated = new Date().toISOString();
      })
      .addCase(predictAiSignal.rejected, (state, action) => {
        state.isLoading = false;
        state.error = action.payload as string;
      });

    // Extract Features
    builder
      .addCase(extractFeatures.fulfilled, (state, action) => {
        // Features are typically used internally, not stored in state
        console.log('Features extracted:', action.payload);
      });

    // Fetch AI Model Status
    builder
      .addCase(fetchAiModelStatus.fulfilled, (state, action) => {
        state.aiModels = action.payload;
      });

    // Approve AI Action
    builder
      .addCase(approveAiAction.fulfilled, (state, action) => {
        console.log('AI Action approved:', action.payload);
      });
  },
});

export const { 
  clearError, 
  updateSignal, 
  updatePositions, 
  addRealtimeOrder, 
  addRealtimeTrade, 
  updatePortfolio 
} = tradingSlice.actions;

// Selectors
export const selectTrading = (state: { trading: TradingState }) => state.trading;
export const selectOrders = (state: { trading: TradingState }) => state.trading.orders;
export const selectPositions = (state: { trading: TradingState }) => state.trading.positions;
export const selectTrades = (state: { trading: TradingState }) => state.trading.trades;
export const selectPortfolio = (state: { trading: TradingState }) => state.trading.portfolio;
export const selectSignals = (state: { trading: TradingState }) => state.trading.signals;
export const selectAiModels = (state: { trading: TradingState }) => state.trading.aiModels;
export const selectTradingLoading = (state: { trading: TradingState }) => state.trading.isLoading;
export const selectTradingError = (state: { trading: TradingState }) => state.trading.error;
export const selectLastUpdated = (state: { trading: TradingState }) => state.trading.lastUpdated;

export default tradingSlice.reducer;
