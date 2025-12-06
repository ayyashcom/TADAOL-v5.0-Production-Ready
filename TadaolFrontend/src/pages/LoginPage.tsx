import React, { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useDispatch, useSelector } from 'react-redux';
import {
  Box,
  Card,
  CardContent,
  TextField,
  Button,
  Typography,
  Alert,
  CircularProgress,
  Divider,
  IconButton,
  InputAdornment,
  Fade,
  Grow
} from '@mui/material';
import {
  Visibility,
  VisibilityOff,
  Email as EmailIcon,
  Lock as LockIcon,
  TrendingUp as TrendingUpIcon
} from '@mui/icons-material';
import { useTranslation } from 'react-i18next';
import { RootState } from '../store';
import { loginUser } from '../store/authSlice';
import LanguageSwitcher from '../components/LanguageSwitcher';

export default function LoginPage() {
  const { t, i18n } = useTranslation();
  const navigate = useNavigate();
  const dispatch = useDispatch();
  const { isLoading: loading, error } = useSelector((state: RootState) => state.auth);

  const [formData, setFormData] = useState({
    email: '',
    password: ''
  });
  const [showPassword, setShowPassword] = useState(false);
  const [fieldErrors, setFieldErrors] = useState<{
    email?: string;
    password?: string;
  }>({});

  const handleInputChange = (field: string) => (
    event: React.ChangeEvent<HTMLInputElement>
  ) => {
    setFormData(prev => ({
      ...prev,
      [field]: event.target.value
    }));
    
    // Clear field error when user starts typing
    if (fieldErrors[field as keyof typeof fieldErrors]) {
      setFieldErrors(prev => ({
        ...prev,
        [field]: undefined
      }));
    }
  };

  const validateForm = () => {
    const errors: typeof fieldErrors = {};

    if (!formData.email) {
      errors.email = t('validation.required');
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email)) {
      errors.email = t('validation.invalidEmail');
    }

    if (!formData.password) {
      errors.password = t('validation.required');
    } else if (formData.password.length < 8) {
      errors.password = t('validation.invalidPassword');
    }

    setFieldErrors(errors);
    return Object.keys(errors).length === 0;
  };

  const handleSubmit = async (event: React.FormEvent) => {
    event.preventDefault();
    
    if (!validateForm()) {
      return;
    }

    try {
      const result = await dispatch(loginUser(formData) as any);
      if (result.meta.requestStatus === 'fulfilled') {
        navigate('/analytics');
      }
    } catch (error) {
      // Error is handled in the auth slice
    }
  };

  const isRTL = i18n.language === 'ar';

  return (
    <Box
      sx={{
        minHeight: '100vh',
        background: 'linear-gradient(135deg, #1E1E1E 0%, #2B2B2B 100%)',
        display: 'flex',
        alignItems: 'center',
        justifyContent: 'center',
        padding: 2,
        position: 'relative',
        overflow: 'hidden',
        direction: isRTL ? 'rtl' : 'ltr'
      }}
    >
      {/* Background decoration */}
      <Box
        sx={{
          position: 'absolute',
          top: 0,
          left: 0,
          right: 0,
          bottom: 0,
          opacity: 0.1,
          backgroundImage: `radial-gradient(circle at 20% 50%, #00D4AA 0%, transparent 50%),
                           radial-gradient(circle at 80% 50%, #F23645 0%, transparent 50%)`,
        }}
      />

      {/* Language Switcher */}
      <Box
        sx={{
          position: 'absolute',
          top: 20,
          [isRTL ? 'left' : 'right']: 20,
          zIndex: 10
        }}
      >
        <LanguageSwitcher />
      </Box>

      {/* Login Card */}
      <Grow in={true} timeout={800}>
        <Card
          sx={{
            maxWidth: 450,
            width: '100%',
            background: 'rgba(43, 43, 43, 0.95)',
            backdropFilter: 'blur(10px)',
            border: '1px solid rgba(255, 255, 255, 0.1)',
            borderRadius: 2,
            boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)',
            position: 'relative',
            zIndex: 1
          }}
        >
          <CardContent sx={{ p: 4 }}>
            {/* Logo and Title */}
            <Box sx={{ textAlign: 'center', mb: 4 }}>
              <Box
                sx={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'center',
                  mb: 2
                }}
              >
                <TrendingUpIcon
                  sx={{
                    fontSize: 40,
                    color: '#00D4AA',
                    mr: isRTL ? 0 : 1,
                    ml: isRTL ? 1 : 0
                  }}
                />
                <Typography
                  variant="h4"
                  component="h1"
                  sx={{
                    color: '#FFFFFF',
                    fontWeight: 'bold',
                    fontFamily: '"Segoe UI", "Roboto", "Helvetica", "Arial", sans-serif',
                    letterSpacing: 1
                  }}
                >
                  TADAOL
                </Typography>
              </Box>
              <Typography
                variant="body2"
                sx={{
                  color: '#B0B0B0',
                  mb: 3
                }}
              >
                {t('analytics.realtimeUpdates')}
              </Typography>
            </Box>

            {/* Error Alert */}
            <Fade in={!!error}>
              <Box sx={{ mb: 2 }}>
                {error && (
                  <Alert
                    severity="error"
                    sx={{
                      backgroundColor: 'rgba(242, 54, 69, 0.1)',
                      color: '#F23645',
                      border: '1px solid rgba(242, 54, 69, 0.3)',
                      '& .MuiAlert-icon': {
                        color: '#F23645'
                      }
                    }}
                  >
                    {error}
                  </Alert>
                )}
              </Box>
            </Fade>

            {/* Login Form */}
            <Box
              component="form"
              onSubmit={handleSubmit}
              sx={{ display: 'flex', flexDirection: 'column', gap: 3 }}
            >
              {/* Email Field */}
              <TextField
                fullWidth
                label={t('auth.email')}
                type="email"
                value={formData.email}
                onChange={handleInputChange('email')}
                error={!!fieldErrors.email}
                helperText={fieldErrors.email}
                disabled={loading}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <EmailIcon sx={{ color: '#00D4AA' }} />
                    </InputAdornment>
                  ),
                  sx: {
                    color: '#FFFFFF',
                    '& .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'rgba(255, 255, 255, 0.2)'
                    },
                    '&:hover .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'rgba(0, 212, 170, 0.5)'
                    },
                    '&.Mui-focused .MuiOutlinedInput-notchedOutline': {
                      borderColor: '#00D4AA'
                    }
                  }
                }}
                InputLabelProps={{
                  sx: {
                    color: '#B0B0B0',
                    '&.Mui-focused': {
                      color: '#00D4AA'
                    }
                  }
                }}
                sx={{
                  '& .MuiFormHelperText-root': {
                    color: '#F23645'
                  }
                }}
              />

              {/* Password Field */}
              <TextField
                fullWidth
                label={t('auth.password')}
                type={showPassword ? 'text' : 'password'}
                value={formData.password}
                onChange={handleInputChange('password')}
                error={!!fieldErrors.password}
                helperText={fieldErrors.password}
                disabled={loading}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <LockIcon sx={{ color: '#00D4AA' }} />
                    </InputAdornment>
                  ),
                  endAdornment: (
                    <InputAdornment position="end">
                      <IconButton
                        onClick={() => setShowPassword(!showPassword)}
                        edge="end"
                        sx={{ color: '#B0B0B0' }}
                      >
                        {showPassword ? <VisibilityOff /> : <Visibility />}
                      </IconButton>
                    </InputAdornment>
                  ),
                  sx: {
                    color: '#FFFFFF',
                    '& .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'rgba(255, 255, 255, 0.2)'
                    },
                    '&:hover .MuiOutlinedInput-notchedOutline': {
                      borderColor: 'rgba(0, 212, 170, 0.5)'
                    },
                    '&.Mui-focused .MuiOutlinedInput-notchedOutline': {
                      borderColor: '#00D4AA'
                    }
                  }
                }}
                InputLabelProps={{
                  sx: {
                    color: '#B0B0B0',
                    '&.Mui-focused': {
                      color: '#00D4AA'
                    }
                  }
                }}
                sx={{
                  '& .MuiFormHelperText-root': {
                    color: '#F23645'
                  }
                }}
              />

              {/* Submit Button */}
              <Button
                type="submit"
                fullWidth
                variant="contained"
                disabled={loading}
                size="large"
                sx={{
                  py: 1.5,
                  background: 'linear-gradient(45deg, #00D4AA 0%, #00B894 100%)',
                  color: '#FFFFFF',
                  fontWeight: 'bold',
                  fontSize: '1.1rem',
                  textTransform: 'none',
                  borderRadius: 1,
                  boxShadow: '0 4px 15px rgba(0, 212, 170, 0.3)',
                  '&:hover': {
                    background: 'linear-gradient(45deg, #00C59D 0%, #00A785 100%)',
                    boxShadow: '0 6px 20px rgba(0, 212, 170, 0.4)'
                  },
                  '&:disabled': {
                    background: 'rgba(255, 255, 255, 0.1)',
                    color: '#666666'
                  }
                }}
              >
                {loading ? (
                  <CircularProgress size={24} sx={{ color: '#FFFFFF' }} />
                ) : (
                  t('auth.login')
                )}
              </Button>
            </Box>

            {/* Divider */}
            <Box sx={{ my: 3, position: 'relative' }}>
              <Divider sx={{ borderColor: 'rgba(255, 255, 255, 0.1)' }} />
              <Box
                sx={{
                  position: 'absolute',
                  top: '50%',
                  left: '50%',
                  transform: 'translate(-50%, -50%)',
                  backgroundColor: '#2B2B2B',
                  px: 2
                }}
              >
                <Typography
                  variant="caption"
                  sx={{ color: '#B0B0B0', fontSize: '0.75rem' }}
                >
                  أو
                </Typography>
              </Box>
            </Box>

            {/* Forgot Password */}
            <Box sx={{ textAlign: 'center' }}>
              <Button
                variant="text"
                size="small"
                sx={{
                  color: '#00D4AA',
                  textTransform: 'none',
                  '&:hover': {
                    backgroundColor: 'rgba(0, 212, 170, 0.1)'
                  }
                }}
              >
                {t('auth.forgotPassword')}
              </Button>
            </Box>

            {/* Register Link */}
            <Box sx={{ textAlign: 'center', mt: 2 }}>
              <Typography variant="body2" sx={{ color: '#B0B0B0' }}>
                ليس لديك حساب؟{' '}
                <Button
                  variant="text"
                  size="small"
                  sx={{
                    color: '#00D4AA',
                    textTransform: 'none',
                    fontWeight: 'bold',
                    '&:hover': {
                      backgroundColor: 'rgba(0, 212, 170, 0.1)'
                    }
                  }}
                >
                  {t('auth.register')}
                </Button>
              </Typography>
            </Box>
          </CardContent>
        </Card>
      </Grow>

      {/* Footer */}
      <Box
        sx={{
          position: 'absolute',
          bottom: 20,
          textAlign: 'center',
          color: '#666666',
          fontSize: '0.75rem',
          zIndex: 1
        }}
      >
        <Typography variant="caption">
          © 2025 TADAOL v5.0 - {t('analytics.tradingPerformance')}
        </Typography>
      </Box>
    </Box>
  );
}
