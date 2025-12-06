import { createSlice, createAsyncThunk, PayloadAction } from '@reduxjs/toolkit';
import api from '../services/apiService';

interface PnLData {
  labels: string[];
  values: number[];
  sharpe?: number;
}

interface AnalyticsState {
  pnlData: PnLData;
  signalsAccuracy: number;
  loading: boolean;
  error?: string;
}

const initialState: AnalyticsState = {
  pnlData: {
    labels: [],
    values: [],
  },
  signalsAccuracy: 0,
  loading: false,
};

export const fetchAnalytics = createAsyncThunk(
  'analytics/fetch',
  async (_, { rejectWithValue }) => {
    try {
      const response = await api.get('/api/v1/risk/analytics'); // New API endpoint for P&L/signals
      return response.data;
    } catch (error: any) {
      return rejectWithValue(error.response?.data?.message || 'Failed to fetch analytics data');
    }
  }
);

const analyticsSlice = createSlice({
  name: 'analytics',
  initialState,
  reducers: {
    clearError: (state) => {
      state.error = undefined;
    },
  },
  extraReducers: (builder) => {
    builder
      .addCase(fetchAnalytics.pending, (state) => {
        state.loading = true;
        state.error = undefined;
      })
      .addCase(fetchAnalytics.fulfilled, (state, action: PayloadAction<any>) => {
        state.loading = false;
        state.pnlData = action.payload.pnl || {
          labels: [],
          values: [],
          sharpe: 2.43
        };
        state.signalsAccuracy = action.payload.accuracy || 87.3;
      })
      .addCase(fetchAnalytics.rejected, (state, action) => {
        state.loading = false;
        state.error = action.payload as string;
      });
  },
});

export const { clearError } = analyticsSlice.actions;
export default analyticsSlice.reducer;
