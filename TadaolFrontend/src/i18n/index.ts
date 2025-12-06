import i18n from 'i18next';
import { initReactI18next } from 'react-i18next';
import LanguageDetector from 'i18next-browser-languagedetector';

// Import translation files
import enTranslations from '../locales/en.json';
import arTranslations from '../locales/ar.json';

const resources = {
  en: {
    translation: enTranslations
  },
  ar: {
    translation: arTranslations
  }
};

i18n
  // Detect user language
  .use(LanguageDetector)
  // Pass the i18n instance to react-i18next
  .use(initReactI18next)
  // Init i18next
  .init({
    resources,
    fallbackLng: 'en',
    debug: process.env.NODE_ENV === 'development',
    
    // Language detection configuration
    detection: {
      order: ['localStorage', 'navigator', 'htmlTag'],
      caches: ['localStorage'],
      lookupLocalStorage: 'i18nextLng',
    },

    // Interpolation configuration
    interpolation: {
      escapeValue: false, // React already escapes
    },

    // React specific options
    react: {
      useSuspense: false,
      bindI18n: 'languageChanged',
      bindI18nStore: 'added removed',
      transEmptyNodeValue: '',
      transSupportBasicHtmlNodes: true,
      transKeepBasicHtmlNodesFor: ['br', 'strong', 'i', 'em', 'span'],
    },

    // RTL/LTR configuration
    supportedLngs: ['en', 'ar'],
    load: 'languageOnly',
    cleanCode: true,

    // Performance optimizations
    preload: ['en', 'ar'],
    lowerCaseLng: false,
  });

// Set RTL/LTR direction based on language
export const setDirection = (language: string) => {
  const dir = language === 'ar' ? 'rtl' : 'ltr';
  document.documentElement.dir = dir;
  document.documentElement.lang = language;
  
  // Update Material-UI direction if needed
  if (language === 'ar') {
    document.body.style.fontFamily = '"Cairo", "Roboto", "Helvetica", "Arial", sans-serif';
  } else {
    document.body.style.fontFamily = '"Roboto", "Helvetica", "Arial", sans-serif';
  }
};

// Set initial direction
setDirection(i18n.language);

// Listen for language changes
i18n.on('languageChanged', (lng) => {
  setDirection(lng);
});

export default i18n;
