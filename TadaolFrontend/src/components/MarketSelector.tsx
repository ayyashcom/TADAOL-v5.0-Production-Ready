import { useState } from 'react';
import { Select, MenuItem, FormControl, InputLabel, Box, Typography } from '@mui/material';

const markets = [
  { value: 'XAUUSD', label: 'Gold/USD' },
  { value: 'BTCUSDT', label: 'Bitcoin/USDT' },
  { value: 'ETHUSDT', label: 'Ethereum/USDT' },
  { value: 'EURUSD', label: 'EUR/USD' },
  { value: 'GBPUSD', label: 'GBP/USD' },
];

export default function MarketSelector() {
  const [market, setMarket] = useState('XAUUSD');

  const handleChange = (event: any) => {
    setMarket(event.target.value);
  };

  return (
    <Box sx={{ minWidth: 120 }}>
      <Typography variant="subtitle2" gutterBottom>
        Select Market
      </Typography>
      <FormControl fullWidth>
        <InputLabel id="market-select-label">Market</InputLabel>
        <Select
          labelId="market-select-label"
          id="market-select"
          value={market}
          label="Market"
          onChange={handleChange}
        >
          {markets.map((option) => (
            <MenuItem key={option.value} value={option.value}>
              {option.label}
            </MenuItem>
          ))}
        </Select>
      </FormControl>
    </Box>
  );
}
