import React, { useState } from 'react';
import {
  Button,
  Menu,
  MenuItem,
  Box,
  Typography,
  IconButton,
  Tooltip,
  Fade,
  useTheme,
  ListItemIcon
} from '@mui/material';
import {
  Language as LanguageIcon,
  ArrowDropDown as ArrowDropDownIcon,
  Check as CheckIcon
} from '@mui/icons-material';
import { useTranslation } from 'react-i18next';

const languages = [
  {
    code: 'en',
    name: 'English',
    flag: '🇺🇸',
    direction: 'ltr'
  },
  {
    code: 'ar',
    name: 'العربية',
    flag: '🇸🇦',
    direction: 'rtl'
  }
];

export default function LanguageSwitcher() {
  const { i18n, t } = useTranslation();
  const theme = useTheme();
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const isRTL = i18n.language === 'ar';

  const currentLanguage = languages.find(lang => lang.code === i18n.language) || languages[0];

  const handleMenuOpen = (event: React.MouseEvent<HTMLElement>) => {
    setAnchorEl(event.currentTarget);
  };

  const handleMenuClose = () => {
    setAnchorEl(null);
  };

  const handleLanguageChange = (languageCode: string) => {
    i18n.changeLanguage(languageCode);
    
    // Update document direction
    const newLanguage = languages.find(lang => lang.code === languageCode);
    if (newLanguage) {
      document.documentElement.dir = newLanguage.direction;
      document.documentElement.lang = languageCode;
    }
    
    handleMenuClose();
  };

  const isMenuOpen = Boolean(anchorEl);

  return (
    <Box>
      {/* Desktop Version */}
      <Box sx={{ display: { xs: 'none', sm: 'block' } }}>
        <Button
          variant="outlined"
          size="small"
          onClick={handleMenuOpen}
          endIcon={<ArrowDropDownIcon />}
          sx={{
            borderColor: 'rgba(0, 212, 170, 0.3)',
            color: '#B0B0B0',
            backgroundColor: 'rgba(43, 43, 43, 0.8)',
            backdropFilter: 'blur(10px)',
            minWidth: 120,
            textTransform: 'none',
            fontSize: '0.875rem',
            fontWeight: 500,
            borderRadius: 1,
            px: 2,
            py: 1,
            '&:hover': {
              borderColor: '#00D4AA',
              backgroundColor: 'rgba(0, 212, 170, 0.1)',
              color: '#00D4AA'
            },
            '&.Mui-focused': {
              borderColor: '#00D4AA',
              backgroundColor: 'rgba(0, 212, 170, 0.1)',
              color: '#00D4AA'
            }
          }}
        >
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Typography variant="body1" sx={{ fontSize: '1.2rem' }}>
              {currentLanguage.flag}
            </Typography>
            <Typography variant="body2" sx={{ color: 'inherit' }}>
              {currentLanguage.name}
            </Typography>
          </Box>
        </Button>

        <Menu
          anchorEl={anchorEl}
          open={isMenuOpen}
          onClose={handleMenuClose}
          TransitionComponent={Fade}
          PaperProps={{
            sx: {
              background: 'rgba(43, 43, 43, 0.95)',
              backdropFilter: 'blur(10px)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              borderRadius: 1,
              mt: 1,
              minWidth: 160,
              boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)'
            }
          }}
        >
          {languages.map((language) => (
            <MenuItem
              key={language.code}
              onClick={() => handleLanguageChange(language.code)}
              selected={language.code === i18n.language}
              sx={{
                color: '#B0B0B0',
                fontSize: '0.875rem',
                fontWeight: 500,
                py: 1,
                px: 2,
                gap: 1,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                borderRadius: 0.5,
                mx: 1,
                my: 0.5,
                '&:hover': {
                  backgroundColor: 'rgba(0, 212, 170, 0.1)',
                  color: '#00D4AA'
                },
                '&.Mui-selected': {
                  backgroundColor: 'rgba(0, 212, 170, 0.2)',
                  color: '#00D4AA'
                },
                '&.Mui-selected:hover': {
                  backgroundColor: 'rgba(0, 212, 170, 0.3)',
                }
              }}
            >
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body1" sx={{ fontSize: '1.1rem' }}>
                  {language.flag}
                </Typography>
                <Typography variant="body2">
                  {language.name}
                </Typography>
              </Box>
              {language.code === i18n.language && (
                <CheckIcon sx={{ fontSize: 16, color: '#00D4AA', ml: 1 }} />
              )}
            </MenuItem>
          ))}
        </Menu>
      </Box>

      {/* Mobile Version */}
      <Box sx={{ display: { xs: 'block', sm: 'none' } }}>
        <Tooltip title={t('settings.language')} placement="bottom">
          <IconButton
            onClick={handleMenuOpen}
            size="small"
            sx={{
              color: '#B0B0B0',
              backgroundColor: 'rgba(43, 43, 43, 0.8)',
              backdropFilter: 'blur(10px)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              '&:hover': {
                backgroundColor: 'rgba(0, 212, 170, 0.1)',
                color: '#00D4AA'
              }
            }}
          >
            <LanguageIcon />
            <Typography variant="caption" sx={{ ml: 0.5, fontSize: '0.7rem' }}>
              {currentLanguage.code.toUpperCase()}
            </Typography>
          </IconButton>
        </Tooltip>

        <Menu
          anchorEl={anchorEl}
          open={isMenuOpen}
          onClose={handleMenuClose}
          TransitionComponent={Fade}
          PaperProps={{
            sx: {
              background: 'rgba(43, 43, 43, 0.95)',
              backdropFilter: 'blur(10px)',
              border: '1px solid rgba(255, 255, 255, 0.1)',
              borderRadius: 1,
              mt: 1,
              minWidth: 160,
              boxShadow: '0 8px 32px rgba(0, 0, 0, 0.3)'
            }
          }}
        >
          {languages.map((language) => (
            <MenuItem
              key={language.code}
              onClick={() => handleLanguageChange(language.code)}
              selected={language.code === i18n.language}
              sx={{
                color: '#B0B0B0',
                fontSize: '0.875rem',
                fontWeight: 500,
                py: 1,
                px: 2,
                gap: 1,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                borderRadius: 0.5,
                mx: 1,
                my: 0.5,
                '&:hover': {
                  backgroundColor: 'rgba(0, 212, 170, 0.1)',
                  color: '#00D4AA'
                },
                '&.Mui-selected': {
                  backgroundColor: 'rgba(0, 212, 170, 0.2)',
                  color: '#00D4AA'
                },
                '&.Mui-selected:hover': {
                  backgroundColor: 'rgba(0, 212, 170, 0.3)',
                }
              }}
            >
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Typography variant="body1" sx={{ fontSize: '1.1rem' }}>
                  {language.flag}
                </Typography>
                <Typography variant="body2">
                  {language.name}
                </Typography>
              </Box>
              {language.code === i18n.language && (
                <CheckIcon sx={{ fontSize: 16, color: '#00D4AA', ml: 1 }} />
              )}
            </MenuItem>
          ))}
        </Menu>
      </Box>
    </Box>
  );
}
