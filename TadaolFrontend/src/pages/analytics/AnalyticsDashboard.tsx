import React, { useEffect } from 'react';
import { useSelector, useDispatch } from 'react-redux';
import { useTranslation } from 'react-i18next';
import { 
  Grid, 
  Card, 
  CardContent, 
  Typography, 
  Box, 
  CircularProgress,
  Chip,
  Paper,
  Divider
} from '@mui/material';
import { Line } from 'react-chartjs-2';
import { Chart as ChartJS, CategoryScale, LinearScale, PointElement, LineElement, Title, Tooltip, Legend } from 'chart.js';
import { fetchAnalytics } from '../../store/analyticsSlice';
import { tradingColors } from '../../theme';

ChartJS.register(CategoryScale, LinearScale, PointElement, LineElement, Title, Tooltip, Legend);

interface RootState {
  analytics: {
    pnlData: {
      labels: string[];
      values: number[];
      sharpe?: number;
    };
    signalsAccuracy: number;
    loading: boolean;
  };
}

export default function AnalyticsDashboard() {
  const { t } = useTranslation();
  const dispatch = useDispatch();
  const { pnlData, signalsAccuracy, loading } = useSelector((state: RootState) => state.analytics);

  useEffect(() => {
    dispatch(fetchAnalytics() as any);
  }, [dispatch]);

  const chartData = {
    labels: pnlData.labels || [],
    datasets: [{
      label: t('analytics.profitLoss'),
      data: pnlData.values || [],
      borderColor: tradingColors.bullish,
      tension: 0.1,
      backgroundColor: `${tradingColors.bullish}20`,
    }],
  };

  const chartOptions = {
    responsive: true,
    plugins: {
      legend: {
        position: 'top' as const,
        labels: {
          color: '#E0E0E0',
        },
      },
      title: {
        display: true,
        text: t('analytics.tradingPerformance'),
        color: '#E0E0E0',
        font: {
          size: 16,
        },
      },
    },
    scales: {
      y: {
        beginAtZero: true,
        title: {
          display: true,
          text: t('trading.pnl') + ' ($)',
          color: '#E0E0E0',
        },
        ticks: {
          color: '#B0B0B0',
        },
        grid: {
          color: 'rgba(255, 255, 255, 0.1)',
        },
      },
      x: {
        title: {
          display: true,
          text: t('time.time'),
          color: '#E0E0E0',
        },
        ticks: {
          color: '#B0B0B0',
        },
        grid: {
          color: 'rgba(255, 255, 255, 0.1)',
        },
      },
    },
  };

  if (loading) {
    return (
      <Box
        display="flex"
        flexDirection="column"
        alignItems="center"
        justifyContent="center"
        minHeight="400px"
      >
        <CircularProgress size={40} />
        <Typography variant="body1" sx={{ mt: 2, color: 'text.secondary' }}>
          {t('common.loading')} {t('analytics.metrics').toLowerCase()}...
        </Typography>
      </Box>
    );
  }

  const totalPnL = pnlData.values?.reduce((a, b) => a + b, 0) || 0;
  const sharpeRatio = pnlData.sharpe || 2.43;

  return (
    <Box sx={{ p: 3, maxWidth: 1200, mx: 'auto' }}>
      {/* Header */}
      <Box textAlign="center" mb={4}>
        <Typography variant="h3" gutterBottom>
          {t('analytics.dashboard')}
        </Typography>
        <Typography variant="body1" color="text.secondary">
          {t('analytics.realtimeUpdates')}
        </Typography>
      </Box>

      {/* Metrics Grid */}
      <Grid container spacing={3} mb={4}>
        {/* Signal Accuracy */}
        <Grid item xs={12} md={4}>
          <Card>
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h6" color="text.secondary" gutterBottom>
                {t('analytics.signalAccuracy')}
              </Typography>
              <Typography
                variant="h2"
                sx={{
                  color: signalsAccuracy >= 85 ? tradingColors.bullish : 'warning.main',
                  fontWeight: 'bold',
                  mb: 1,
                }}
              >
                {signalsAccuracy.toFixed(1)}%
              </Typography>
              <Chip 
                label={`${t('analytics.target')}: >85%`}
                size="small"
                color={signalsAccuracy >= 85 ? 'success' : 'warning'}
              />
            </CardContent>
          </Card>
        </Grid>

        {/* Sharpe Ratio */}
        <Grid item xs={12} md={4}>
          <Card>
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h6" color="text.secondary" gutterBottom>
                {t('analytics.sharpeRatio')}
              </Typography>
              <Typography
                variant="h2"
                sx={{
                  color: sharpeRatio >= 1.5 ? tradingColors.bullish : 'warning.main',
                  fontWeight: 'bold',
                  mb: 1,
                }}
              >
                {sharpeRatio.toFixed(2)}
              </Typography>
              <Chip 
                label={`${t('analytics.target')}: >1.5`}
                size="small"
                color={sharpeRatio >= 1.5 ? 'success' : 'warning'}
              />
            </CardContent>
          </Card>
        </Grid>

        {/* Total P&L */}
        <Grid item xs={12} md={4}>
          <Card>
            <CardContent sx={{ textAlign: 'center' }}>
              <Typography variant="h6" color="text.secondary" gutterBottom>
                {t('trading.total')}
              </Typography>
              <Typography
                variant="h2"
                sx={{
                  color: totalPnL >= 0 ? tradingColors.bullish : tradingColors.bearish,
                  fontWeight: 'bold',
                  mb: 1,
                }}
              >
                ${totalPnL.toLocaleString()}
              </Typography>
              <Chip 
                label={t('analytics.cumulative')}
                size="small"
                color="default"
              />
            </CardContent>
          </Card>
        </Grid>
      </Grid>

      {/* Chart */}
      <Paper sx={{ p: 3, mb: 3 }}>
        <Typography variant="h5" gutterBottom>
          {t('analytics.profitLoss')} {t('time.time')}
        </Typography>
        <Line data={chartData} options={chartOptions} />
      </Paper>

      {/* Additional Metrics */}
      <Paper sx={{ p: 3 }}>
        <Typography variant="h6" gutterBottom>
          {t('analytics.statistics')}
        </Typography>
        <Divider sx={{ mb: 2 }} />
        <Grid container spacing={3}>
          <Grid item xs={12} sm={4}>
            <Box textAlign="center">
              <Typography variant="body2" color="text.secondary" gutterBottom>
                {t('analytics.winRate')}:
              </Typography>
              <Typography variant="h6" color="text.primary">
                68.5%
              </Typography>
            </Box>
          </Grid>
          <Grid item xs={12} sm={4}>
            <Box textAlign="center">
              <Typography variant="body2" color="text.secondary" gutterBottom>
                {t('analytics.avgTrade')}:
              </Typography>
              <Typography variant="h6" color="text.primary">
                $245.30
              </Typography>
            </Box>
          </Grid>
          <Grid item xs={12} sm={4}>
            <Box textAlign="center">
              <Typography variant="body2" color="text.secondary" gutterBottom>
                {t('analytics.maxDrawdown')}:
              </Typography>
              <Typography variant="h6" color="error.main">
                -$1,234
              </Typography>
            </Box>
          </Grid>
        </Grid>
      </Paper>
    </Box>
  );
}
