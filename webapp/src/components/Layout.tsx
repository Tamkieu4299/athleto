import { Link, Outlet } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { fetchClubSummary, fetchCapabilities, logout } from '../api/client';
import { useI18n } from '../i18n/I18nContext';

export function Layout() {
  const { t, locale, setLocale } = useI18n();
  const token = localStorage.getItem('athleto_token');
  const { data: club } = useQuery({
    queryKey: ['club-summary'],
    queryFn: fetchClubSummary,
  });
  const { data: caps } = useQuery({
    queryKey: ['capabilities', token],
    queryFn: fetchCapabilities,
    enabled: Boolean(token),
  });

  return (
    <div className="min-h-screen flex flex-col">
      <header className="border-b border-slate-700/80 bg-slate-900/90 backdrop-blur">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-3 px-4 py-3">
          <Link to="/" className="text-lg font-semibold tracking-tight text-emerald-400">
            {club?.display_name ?? 'Athleto'}
          </Link>
          <nav className="flex flex-wrap items-center gap-3 text-sm">
            <Link to="/" className="text-slate-200 hover:text-white">
              {t('standings')}
            </Link>
            <label className="flex items-center gap-1 text-slate-400">
              <span>{t('language')}</span>
              <select
                className="rounded border border-slate-600 bg-slate-800 px-2 py-1 text-slate-100"
                value={locale}
                onChange={(e) => setLocale(e.target.value as 'vi' | 'en')}
              >
                <option value="vi">VI</option>
                <option value="en">EN</option>
              </select>
            </label>
            {token ? (
              <>
                {caps?.can_edit && (
                  <span className="rounded bg-emerald-900/50 px-2 py-0.5 text-emerald-300">
                    {t('organizer_tools')}
                  </span>
                )}
                <button
                  type="button"
                  className="text-slate-300 hover:text-white"
                  onClick={() => {
                    logout();
                    window.location.href = '/';
                  }}
                >
                  {t('sign_out')}
                </button>
              </>
            ) : (
              <Link to="/login" className="text-slate-300 hover:text-white">
                {t('sign_in')}
              </Link>
            )}
          </nav>
        </div>
      </header>
      <main className="mx-auto w-full max-w-6xl flex-1 px-4 py-6">
        <Outlet />
      </main>
      <footer className="border-t border-slate-800 py-4 text-center text-xs text-slate-500">
        Athleto Community
      </footer>
    </div>
  );
}