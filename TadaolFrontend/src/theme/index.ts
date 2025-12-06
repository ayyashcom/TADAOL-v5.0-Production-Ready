import { createTheme, ThemeOptions } from '@mui/material/styles';

// Base theme configuration for trading platform (TradeView-like)
const baseTheme: ThemeOptions = {
  typography: {
    fontFamily: '"Roboto", "Helvetica", "Arial", sans-serif',
    h1: {
      fontSize: '2.5rem',
      fontWeight: 600,
    },
    h2: {
      fontSize: '2rem',
      fontWeight: 600,
    },
    h3: {
      fontSize: '1.75rem',
      fontWeight: 600,
    },
    h4: {
      fontSize: '1.5rem',
      fontWeight: 600,
    },
    h5: {
      fontSize: '1.25rem',
      fontWeight: 600,
    },
    h6: {
      fontSize: '1rem',
      fontWeight: 600,
    },
    body1: {
      fontSize: '0.875rem',
      lineHeight: 1.5,
    },
    body2: {
      fontSize: '0.8125rem',
      lineHeight: 1.43,
    },
    caption: {
      fontSize: '0.75rem',
      lineHeight: 1.66,
    },
  },
  shape: {
    borderRadius: 4,
  },
  spacing: 8,
};

// Dark theme configuration (TradeView-like)
export const darkTheme = createTheme({
  ...baseTheme,
  palette: {
    mode: 'dark',
    // Primary colors - Trading platform green/red scheme
    primary: {
      main: '#00D4AA', // Trading green
      light: '#1FE0BA',
      dark: '#00A786',
      contrastText: '#000000',
    },
    secondary: {
      main: '#F23645', // Trading red
      light: '#F55865',
      dark: '#C12A36',
      contrastText: '#FFFFFF',
    },
    // Background colors
    background: {
      default: '#1E1E1E', // Dark background
      paper: '#2B2B2B',    // Card background
    },
    // Text colors
    text: {
      primary: '#E0E0E0',     // Main text
      secondary: '#B0B0B0',   // Secondary text
      disabled: '#757575',     // Disabled text
    },
    // Status colors
    success: {
      main: '#26A69A',
      light: '#4DB6AC',
      dark: '#00897B',
    },
    error: {
      main: '#EF5350',
      light: '#E57373',
      dark: '#C62828',
    },
    warning: {
      main: '#FFA726',
      light: '#FFB74D',
      dark: '#F57C00',
    },
    info: {
      main: '#42A5F5',
      light: '#64B5F6',
      dark: '#1976D2',
    },
    // Divider and borders
    divider: 'rgba(255, 255, 255, 0.12)',
  },
  components: {
    // Button components
    MuiButton: {
      styleOverrides: {
        root: {
          textTransform: 'none',
          fontWeight: 500,
          borderRadius: 4,
          padding: '8px 16px',
        },
        contained: {
          boxShadow: '0 2px 4px rgba(0,0,0,0.2)',
          '&:hover': {
            boxShadow: '0 4px 8px rgba(0,0,0,0.3)',
          },
        },
        outlined: {
          borderWidth: 1,
        },
      },
    },
    // Card components
    MuiCard: {
      styleOverrides: {
        root: {
          backgroundColor: '#2B2B2B',
          boxShadow: '0 2px 8px rgba(0,0,0,0.3)',
        },
      },
    },
    // Paper components
    MuiPaper: {
      styleOverrides: {
        root: {
          backgroundColor: '#2B2B2B',
          backgroundImage: 'none',
        },
        elevation1: {
          boxShadow: '0 2px 4px rgba(0,0,0,0.2)',
        },
        elevation2: {
          boxShadow: '0 4px 8px rgba(0,0,0,0.3)',
        },
        elevation3: {
          boxShadow: '0 8px 16px rgba(0,0,0,0.4)',
        },
      },
    },
    // Table components
    MuiTable: {
      styleOverrides: {
        root: {
          backgroundColor: '#2B2B2B',
        },
      },
    },
    MuiTableCell: {
      styleOverrides: {
        root: {
          borderColor: 'rgba(255, 255, 255, 0.12)',
          padding: '12px 16px',
        },
        head: {
          backgroundColor: '#1E1E1E',
          color: '#E0E0E0',
          fontWeight: 600,
          fontSize: '0.875rem',
        },
        body: {
          color: '#E0E0E0',
          fontSize: '0.8125rem',
        },
      },
    },
    MuiTableRow: {
      styleOverrides: {
        root: {
          '&:hover': {
            backgroundColor: 'rgba(255, 255, 255, 0.04)',
          },
        },
      },
    },
    // Input components
    MuiTextField: {
      styleOverrides: {
        root: {
          '& .MuiOutlinedInput-root': {
            backgroundColor: '#2B2B2B',
            '& fieldset': {
              borderColor: 'rgba(255, 255, 255, 0.23)',
            },
            '&:hover fieldset': {
              borderColor: 'rgba(255, 255, 255, 0.4)',
            },
            '&.Mui-focused fieldset': {
              borderColor: '#00D4AA',
            },
          },
          '& .MuiInputLabel-root': {
            color: '#B0B0B0',
          },
          '& .MuiInputBase-input': {
            color: '#E0E0E0',
          },
        },
      },
    },
    // Select components
    MuiSelect: {
      styleOverrides: {
        root: {
          backgroundColor: '#2B2B2B',
          color: '#E0E0E0',
        },
      },
    },
    // AppBar components
    MuiAppBar: {
      styleOverrides: {
        root: {
          backgroundColor: '#1A1A1A',
          borderBottom: '1px solid rgba(255, 255, 255, 0.12)',
          boxShadow: 'none',
        },
      },
    },
    // Drawer components
    MuiDrawer: {
      styleOverrides: {
        paper: {
          backgroundColor: '#1A1A1A',
          borderRight: '1px solid rgba(255, 255, 255, 0.12)',
        },
      },
    },
    // Divider components
    MuiDivider: {
      styleOverrides: {
        root: {
          borderColor: 'rgba(255, 255, 255, 0.12)',
        },
      },
    },
    // Chip components
    MuiChip: {
      styleOverrides: {
        root: {
          backgroundColor: '#2B2B2B',
          color: '#E0E0E0',
        },
        colorPrimary: {
          backgroundColor: '#00D4AA',
          color: '#000000',
        },
        colorSecondary: {
          backgroundColor: '#F23645',
          color: '#FFFFFF',
        },
      },
    },
    // Tabs components
    MuiTabs: {
      styleOverrides: {
        root: {
          backgroundColor: '#1E1E1E',
          borderBottom: '1px solid rgba(255, 255, 255, 0.12)',
        },
        indicator: {
          backgroundColor: '#00D4AA',
        },
      },
    },
  },
});

// Light theme configuration (for comparison/future use)
export const lightTheme = createTheme({
  ...baseTheme,
  palette: {
    mode: 'light',
    primary: {
      main: '#1976D2',
    },
    secondary: {
      main: '#DC004E',
    },
    background: {
      default: '#FAFAFA',
      paper: '#FFFFFF',
    },
    text: {
      primary: '#212121',
      secondary: '#757575',
    },
  },
});

// Export default theme (dark)
export default darkTheme;

// Theme for RTL (Arabic) support
export const rtlTheme = createTheme(darkTheme, {
  direction: 'rtl',
});

// Custom trading-specific colors
export const tradingColors = {
  bullish: '#00D4AA',    // Green for buy/profit
  bearish: '#F23645',    // Red for sell/loss
  neutral: '#FFA726',    // Orange for neutral
  background: '#1E1E1E',
  surface: '#2B2B2B',
  border: 'rgba(255, 255, 255, 0.12)',
  text: {
    primary: '#E0E0E0',
    secondary: '#B0B0B0',
    disabled: '#757575',
  },
};

// Trading-specific typography
export const tradingTypography = {
  price: {
    fontSize: '1.25rem',
    fontWeight: 600,
    fontFamily: '"Roboto Mono", monospace',
  },
  change: {
    fontSize: '0.875rem',
    fontWeight: 500,
    fontFamily: '"Roboto Mono", monospace',
  },
  symbol: {
    fontSize: '1rem',
    fontWeight: 600,
    fontFamily: '"Roboto", sans-serif',
  },
  small: {
    fontSize: '0.75rem',
    fontFamily: '"Roboto", sans-serif',
  },
};
