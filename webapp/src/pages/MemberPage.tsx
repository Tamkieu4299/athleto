import { Link, useParams } from 'react-router-dom';
import { useQuery } from '@tanstack/react-query';
import { fetchMember, submitClaim } from '../api/client';
import { useI18n } from '../i18n/I18nContext';

export function MemberPage() {
  const { id } = useParams<{ id: string }>();
  const { t } = useI18n();
  const token = localStorage.getItem('athleto_token');

  const { data: member, refetch } = useQuery({
    queryKey: ['member', id],
    queryFn: () => fetchMember(id!),
    enabled: Boolean(id),
  });

  if (!member) {
    return <p className="text-slate-400">…</p>;
  }

  return (
    <div className="space-y-6">
      <Link to="/" className="text-sm text-emerald-400 hover:underline">
        ← {t('back')}
      </Link>
      <div className="flex flex-wrap items-start gap-4">
        {member.avatar_url ? (
          <img
            src={member.avatar_url}
            alt=""
            className="h-20 w-20 rounded-full border border-slate-600 object-cover"
          />
        ) : (
          <div className="flex h-20 w-20 items-center justify-center rounded-full bg-slate-800 text-2xl text-slate-500">
            {member.roster_name.slice(0, 1)}
          </div>
        )}
        <div>
          <h1 className="text-2xl font-bold">{member.roster_name}</h1>
          <p className="text-slate-400">
            {member.group?.name ?? '—'} · {member.gender}
            {member.veteran && ` · ${t('veteran')}`}
          </p>
        </div>
      </div>

      {token ? (
        <button
          type="button"
          className="rounded-lg bg-emerald-700 px-4 py-2 text-sm font-medium hover:bg-emerald-600"
          onClick={async () => {
            try {
              await submitClaim(member.id);
              alert('OK');
            } catch (e) {
              alert(e instanceof Error ? e.message : 'Error');
            }
            refetch();
          }}
        >
          {t('claim_this')}
        </button>
      ) : (
        <Link to="/login" className="text-emerald-400 hover:underline">
          {t('sign_in')} — {t('claim_this')}
        </Link>
      )}

      <section>
        <h2 className="mb-2 text-sm font-semibold uppercase text-slate-400">{t('season')}</h2>
        <ul className="divide-y divide-slate-800 rounded-lg border border-slate-700">
          {member.seasons.map((s) => (
            <li key={s.season_id} className="flex justify-between px-4 py-3 text-sm">
              <span>{s.season_name}</span>
              <span className="text-slate-300">
                {s.withdrawn ? '—' : s.club_rating ?? '—'}
              </span>
            </li>
          ))}
        </ul>
      </section>
    </div>
  );
}