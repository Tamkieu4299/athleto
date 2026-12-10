import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useState,
  type ReactNode,
} from 'react';
import { messages, type Locale } from './messages';

type I18nContextValue = {
  locale: Locale;
  setLocale: (l: Locale) => void;
  t: (key: keyof (typeof messages)['vi']) => string;
};

const I18nContext = createContext<I18nContextValue | null>(null);

export function I18nProvider({ children }: { children: ReactNode }) {
  const [locale, setLocale] = useState<Locale>(() => {
    const stored = localStorage.getItem('athleto_locale');
    return stored === 'en' ? 'en' : 'vi';
  });

  const setLocalePersist = useCallback((l: Locale) => {
    localStorage.setItem('athleto_locale', l);
    setLocale(l);
  }, []);

  const t = useCallback(
    (key: keyof (typeof messages)['vi']) => messages[locale][key] ?? key,
    [locale],
  );

  const value = useMemo(
    () => ({ locale, setLocale: setLocalePersist, t }),
    [locale, setLocalePersist, t],
  );

  return <I18nContext.Provider value={value}>{children}</I18nContext.Provider>;
}

export function useI18n() {
  const ctx = useContext(I18nContext);
  if (!ctx) throw new Error('I18nProvider missing');
  return ctx;
}