import React, { useState, useEffect } from 'react';
import {
  Container,
  AppBar,
  Toolbar,
  Typography,
  Box,
  Grid,
  Paper,
  IconButton,
  Badge,
  Drawer,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  Divider,
  useTheme,
  useMediaQuery,
  Fab,
  Tooltip
} from '@mui/material';
import {
  Menu as MenuIcon,
  Notifications as NotificationsIcon,
  AccountCircle as AccountIcon,
  TrendingUp as TrendingUpIcon,
  Timeline as TimelineIcon,
  Assessment as AssessmentIcon,
  Settings as SettingsIcon,
  Logout as LogoutIcon,
  Dashboard as DashboardIcon,
  ShowChart as ChartIcon
} from '@mui/icons-material';
import { useSelector, useDispatch } from 'react-redux';
import { RootState } from '../store';
import { logoutUser } from '../store/authSlice';
import { useTranslation } from 'react-i18next';
import MarketSelector from './MarketSelector';
import NotificationsPanel from './NotificationsPanel';
import LanguageSwitcher from './LanguageSwitcher';

interface TradingLayoutProps {
  children?: React.ReactNode;
}

export default function TradingLayout({ children }: TradingLayoutProps) {
  const { t, i18n } = useTranslation();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const dispatch = useDispatch();
  const { user } = useSelector((state: RootState) => state.auth);
  const [drawerOpen, setDrawerOpen] = useState(false);
  const [notificationsCount, setNotificationsCount] = useState(3);

  const isRTL = i18n.language === 'ar';

  const handleDrawerToggle = () => {
    setDrawerOpen(!drawerOpen);
  };

  const handleLogout = async () => {
    try {
      await dispatch(logoutUser() as any);
      window.location.href = '/login';
    } catch (error) {
      console.error('Logout failed:', error);
    }
  };

  const menuItems = [
    {
      text: t('navigation.dashboard'),
      icon: <DashboardIcon />,
      path: '/'
    },
    {
      text: t('navigation.analytics'),
      icon: <AssessmentIcon />,
      path: '/analytics'
    },
    {
      text: t('trading.orderBook'),
      icon: <TimelineIcon />,
      path: '/orderbook'
    },
    {
      text: t('portfolio.portfolio'),
      icon: <ChartIcon />,
      path: '/portfolio'
    },
    {
      text: t('navigation.settings'),
      icon: <SettingsIcon />,
      path: '/settings'
    }
  ];

  const drawer = (
    <Box
      sx={{
        width: 280,
        height: '100%',
        background: 'linear-gradient(180deg, #2B2B2B 0%, #1E1E1E 100%)',
        borderRight: '1px solid rgba(255, 255, 255, 0.1)'
      }}
    >
      {/* Logo Section */}
      <Box
        sx={{
          p: 3,
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          borderBottom: '1px solid rgba(255, 255, 255, 0.1)'
        }}
      >
        <TrendingUpIcon
          sx={{
            fontSize: 32,
            color: '#00D4AA',
            mr: isRTL ? 0 : 2,
            ml: isRTL ? 2 : 0
          }}
        />
        <Typography
          variant="h6"
          sx={{
            color: '#FFFFFF',
            fontWeight: 'bold',
            fontFamily: '"Segoe UI", "Roboto", "Helvetica", "Arial", sans-serif'
          }}
        >
          TADAOL
        </Typography>
      </Box>

      {/* User Info */}
      <Box sx={{ p: 3, borderBottom: '1px solid rgba(255, 255, 255, 0.1)' }}>
        <Box sx={{ display: 'flex', alignItems: 'center', mb: 2 }}>
          <AccountIcon sx={{ color: '#00D4AA', mr: 2, fontSize: 24 }} />
          <Box>
            <Typography variant="body2" sx={{ color: '#B0B0B0', fontSize: '0.8rem' }}>
              {t('auth.welcome')}
            </Typography>
            <Typography variant="body1" sx={{ color: '#FFFFFF', fontWeight: 'bold' }}>
              {user ? `${user.firstName} ${user.lastName}` : 'Guest'}
            </Typography>
          </Box>
        </Box>
      </Box>

      {/* Navigation Menu */}
      <List sx={{ px: 2, py: 2 }}>
        {menuItems.map((item, index) => (
          <ListItem
            key={index}
            component="a"
            href={item.path}
            sx={{
              borderRadius: 1,
              mb: 1,
              color: '#B0B0B0',
              '&:hover': {
                backgroundColor: 'rgba(0, 212, 170, 0.1)',
                color: '#00D4AA'
              },
              '&.active': {
                backgroundColor: 'rgba(0, 212, 170, 0.2)',
                color: '#00D4AA'
              }
            }}
          >
            <ListItemIcon sx={{ color: 'inherit', minWidth: 40 }}>
              {item.icon}
            </ListItemIcon>
            <ListItemText 
              primary={item.text}
              sx={{
                '& .MuiListItemText-primary': {
                  fontSize: '0.9rem',
                  fontWeight: 500
                }
              }}
            />
          </ListItem>
        ))}
      </List>

      <Divider sx={{ mx: 2, borderColor: 'rgba(255, 255, 255, 0.1)' }} />

      {/* Language Switcher */}
      <Box sx={{ p: 3 }}>
        <LanguageSwitcher />
      </Box>

      {/* Logout */}
      <Box sx={{ p: 2, mt: 'auto' }}>
        <ListItem
          onClick={handleLogout}
          sx={{
            borderRadius: 1,
            color: '#F23645',
            cursor: 'pointer',
            '&:hover': {
              backgroundColor: 'rgba(242, 54, 69, 0.1)'
            }
          }}
        >
          <ListItemIcon sx={{ color: 'inherit', minWidth: 40 }}>
            <LogoutIcon />
          </ListItemIcon>
          <ListItemText 
            primary={t('navigation.logout')}
            sx={{
              '& .MuiListItemText-primary': {
                fontSize: '0.9rem',
                fontWeight: 500
              }
            }}
          />
        </ListItem>
      </Box>
    </Box>
  );

  return (
    <Box sx={{ display: 'flex', minHeight: '100vh' }}>
      {/* Top AppBar */}
      <AppBar
        position="fixed"
        sx={{
          zIndex: theme.zIndex.drawer + 1,
          background: 'linear-gradient(90deg, #1E1E1E 0%, #2B2B2B 100%)',
          borderBottom: '1px solid rgba(255, 255, 255, 0.1)',
          boxShadow: 'none'
        }}
      >
        <Toolbar>
          <IconButton
            color="inherit"
            aria-label="open drawer"
            edge="start"
            onClick={handleDrawerToggle}
            sx={{ 
              mr: isRTL ? 0 : 2, 
              ml: isRTL ? 2 : 0,
              display: { sm: 'none' },
              color: '#00D4AA'
            }}
          >
            <MenuIcon />
          </IconButton>

          {/* Logo for Desktop */}
          <Box
            sx={{
              display: { xs: 'none', sm: 'flex' },
              alignItems: 'center',
              flexGrow: 1
            }}
          >
            <TrendingUpIcon
              sx={{
                fontSize: 28,
                color: '#00D4AA',
                mr: isRTL ? 0 : 1,
                ml: isRTL ? 1 : 0
              }}
            />
            <Typography
              variant="h6"
              noWrap
              sx={{
                color: '#FFFFFF',
                fontWeight: 'bold',
                fontFamily: '"Segoe UI", "Roboto", "Helvetica", "Arial", sans-serif'
              }}
            >
              TADAOL Trading Platform
            </Typography>
          </Box>

          {/* Right Side Actions */}
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            {/* Market Selector */}
            <Box sx={{ display: { xs: 'none', md: 'block' } }}>
              <MarketSelector />
            </Box>

            {/* Notifications */}
            <Tooltip title={t('notifications.notifications')}>
              <IconButton
                sx={{
                  color: '#B0B0B0',
                  '&:hover': {
                    color: '#00D4AA'
                  }
                }}
              >
                <Badge badgeContent={notificationsCount} color="error">
                  <NotificationsIcon />
                </Badge>
              </IconButton>
            </Tooltip>

            {/* User Avatar */}
            <Tooltip title={t('navigation.profile')}>
              <IconButton
                sx={{
                  color: '#B0B0B0',
                  '&:hover': {
                    color: '#00D4AA'
                  }
                }}
              >
                <AccountIcon />
              </IconButton>
            </Tooltip>
          </Box>
        </Toolbar>
      </AppBar>

      {/* Sidebar Drawer */}
      <Box
        component="nav"
        sx={{ width: { md: 280 }, flexShrink: { md: 0 } }}
      >
        {/* Mobile Drawer */}
        <Drawer
          variant="temporary"
          open={drawerOpen}
          onClose={handleDrawerToggle}
          ModalProps={{
            keepMounted: true
          }}
          sx={{
            display: { xs: 'block', md: 'none' },
            '& .MuiDrawer-paper': {
              boxSizing: 'border-box',
              width: 280,
              background: 'transparent'
            }
          }}
        >
          {drawer}
        </Drawer>

        {/* Desktop Drawer */}
        <Drawer
          variant="permanent"
          sx={{
            display: { xs: 'none', md: 'block' },
            '& .MuiDrawer-paper': {
              boxSizing: 'border-box',
              width: 280,
              borderRight: '1px solid rgba(255, 255, 255, 0.1)',
              background: 'transparent'
            }
          }}
          open
        >
          {drawer}
        </Drawer>
      </Box>

      {/* Main Content */}
      <Box
        component="main"
        sx={{
          flexGrow: 1,
          p: 3,
          width: { md: `calc(100% - 280px)` },
          mt: 8, // AppBar height
          background: 'linear-gradient(180deg, #1E1E1E 0%, #2B2B2B 100%)',
          minHeight: '100vh'
        }}
      >
        {/* Mobile Market Selector */}
        {isMobile && (
          <Box sx={{ mb: 2 }}>
            <MarketSelector />
          </Box>
        )}

        {/* Main Trading Content */}
        <Grid container spacing={3}>
          <Grid item xs={12}>
            <Paper
              sx={{
                background: 'rgba(43, 43, 43, 0.95)',
                backdropFilter: 'blur(10px)',
                border: '1px solid rgba(255, 255, 255, 0.1)',
                borderRadius: 2,
                p: 2,
                minHeight: 400
              }}
            >
              {children || (
                <Box
                  sx={{
                    display: 'flex',
                    flexDirection: 'column',
                    alignItems: 'center',
                    justifyContent: 'center',
                    height: 400,
                    color: '#B0B0B0'
                  }}
                >
                  <TrendingUpIcon sx={{ fontSize: 64, mb: 2, color: '#00D4AA' }} />
                  <Typography variant="h6" sx={{ mb: 1, color: '#FFFFFF' }}>
                    {t('analytics.dashboard')}
                  </Typography>
                  <Typography variant="body2" align="center">
                    {t('analytics.realtimeUpdates')}
                  </Typography>
                </Box>
              )}
            </Paper>
          </Grid>
        </Grid>

        {/* Floating Action Button for Mobile */}
        {isMobile && (
          <Fab
            color="primary"
            aria-label="notifications"
            sx={{
              position: 'fixed',
              bottom: 16,
              [isRTL ? 'left' : 'right']: 16,
              background: 'linear-gradient(45deg, #00D4AA 0%, #00B894 100%)',
              '&:hover': {
                background: 'linear-gradient(45deg, #00C59D 0%, #00A785 100%)'
              }
            }}
          >
            <Badge badgeContent={notificationsCount} color="error">
              <NotificationsIcon />
            </Badge>
          </Fab>
        )}
      </Box>
    </Box>
  );
}
