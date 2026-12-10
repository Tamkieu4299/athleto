import { useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import { useQuery, useQueryClient } from '@tanstack/react-query';
import type { ReactNode } from 'react';
import {
  decideClaim,
  fetchCapabilities,
  fetchGroups,
  fetchNotice,
  fetchPendingClaims,
  fetchSeasons,
  fetchStandings,
  setNotice,
  upsertMember,
  type StandingsQuery,
} from '../api/client';
import { useI18n } from '../i18n/I18nContext';

const NOTICE_KEY = 'athleto_notice_dismissed';

export function StandingsPage() {
  const { t } = useI18n();
  const qc = useQueryClient();
  const token = localStorage.getItem('athleto_token');

  const { data: seasons } = useQuery({ queryKey: ['seasons'], queryFn: fetchSeasons });
  const defaultSeason = seasons?.find((s) => s.is_open)?.id ?? seasons?.[0]?.id ?? '';
  const [seasonId, setSeasonId] = useState('');
  const activeSeason = seasonId || defaultSeason;

  const [filtersOpen, setFiltersOpen] = useState(false);
  const [gender, setGender] = useState('');
  const [groupId, setGroupId] = useState('');
  const [veteranOnly, setVeteranOnly] = useState(false);
  const [ratingMin, setRatingMin] = useState('');
  const [ratingMax, setRatingMax] = useState('');
  const [movedOnly, setMovedOnly] = useState(false);
  const [search, setSearch] = useState('');
  const [sort, setSort] = useState('rank');

  const query: StandingsQuery = useMemo(
    () => ({
      season_id: activeSeason,
      gender: gender || undefined,
      group_id: groupId || undefined,
      veteran: veteranOnly ? true : undefined,
      rating_min: ratingMin ? Number(ratingMin) : undefined,
      rating_max: ratingMax ? Number(ratingMax) : undefined,
      moved_only: movedOnly,
      search: search || undefined,
      sort,
    }),
    [activeSeason, gender, groupId, veteranOnly, ratingMin, ratingMax, movedOnly, search, sort],
  );

  const { data: groups } = useQuery({ queryKey: ['groups'], queryFn: fetchGroups });
  const { data: standings } = useQuery({
    queryKey: ['standings', query],
    queryFn: () => fetchStandings(query),
    enabled: Boolean(activeSeason),
  });
  const { data: notice } = useQuery({ queryKey: ['notice'], queryFn: fetchNotice });

  const [dismissedVersion, setDismissedVersion] = useState(() =>
    localStorage.getItem(NOTICE_KEY),
  );
  const showNotice = notice && dismissedVersion !== notice.version;

  const { data: caps } = useQuery({
    queryKey: ['capabilities', token],
    queryFn: fetchCapabilities,
    enabled: Boolean(token),
  });
  const { data: pendingClaims } = useQuery({
    queryKey: ['pending-claims'],
    queryFn: fetchPendingClaims,
    enabled: Boolean(token && caps?.can_edit),
  });

  const filterPanel = (
    <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('search')}</span>
        <input
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={search}
          onChange={(e) => setSearch(e.target.value)}
        />
      </label>
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('sort_rank')}</span>
        <select
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={sort}
          onChange={(e) => setSort(e.target.value)}
        >
          <option value="rank">{t('sort_rank')}</option>
          <option value="name">{t('sort_name')}</option>
          <option value="rise">{t('sort_rise')}</option>
          <option value="fall">{t('sort_fall')}</option>
        </select>
      </label>
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('gender')}</span>
        <select
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={gender}
          onChange={(e) => setGender(e.target.value)}
        >
          <option value="">{t('gender_all')}</option>
          <option value="male">{t('gender_male')}</option>
          <option value="female">{t('gender_female')}</option>
        </select>
      </label>
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('group')}</span>
        <select
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={groupId}
          onChange={(e) => setGroupId(e.target.value)}
        >
          <option value="">{t('gender_all')}</option>
          {groups?.map((g) => (
            <option key={g.id} value={g.id}>
              {g.name}
            </option>
          ))}
        </select>
      </label>
      <label className="flex items-center gap-2 text-sm">
        <input
          type="checkbox"
          checked={veteranOnly}
          onChange={(e) => setVeteranOnly(e.target.checked)}
        />
        {t('veteran_only')}
      </label>
      <label className="flex items-center gap-2 text-sm">
        <input type="checkbox" checked={movedOnly} onChange={(e) => setMovedOnly(e.target.checked)} />
        {t('moved_only')}
      </label>
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('rating_min')}</span>
        <input
          type="number"
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={ratingMin}
          onChange={(e) => setRatingMin(e.target.value)}
        />
      </label>
      <label className="flex flex-col gap-1 text-sm">
        <span className="text-slate-400">{t('rating_max')}</span>
        <input
          type="number"
          className="rounded border border-slate-600 bg-slate-800 px-2 py-1.5"
          value={ratingMax}
          onChange={(e) => setRatingMax(e.target.value)}
        />
      </label>
    </div>
  );

  return (
    <div className="space-y-6">
      {showNotice && (
        <div className="flex flex-col gap-2 rounded-lg border border-amber-700/50 bg-amber-950/40 px-4 py-3 sm:flex-row sm:items-center sm:justify-between">
          <p className="text-amber-100">{notice.text}</p>
          <button
            type="button"
            className="shrink-0 text-sm text-amber-300 underline"
            onClick={() => {
              localStorage.setItem(NOTICE_KEY, notice.version);
              setDismissedVersion(notice.version);
            }}
          >
            {t('dismiss_notice')}
          </button>
        </div>
      )}

      <div className="flex flex-wrap items-end justify-between gap-4">
        <PageHeading title={t('standings')} count={standings?.member_count} label={t('member_count')} />
        <label className="flex flex-col gap-1 text-sm">
          <span className="text-slate-400">{t('season')}</span>
          <select
            className="rounded border border-slate-600 bg-slate-800 px-3 py-2 min-w-[8rem]"
            value={activeSeason}
            onChange={(e) => setSeasonId(e.target.value)}
          >
            {seasons?.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name} {s.is_open ? '•' : ''}
              </option>
            ))}
          </select>
        </label>
      </div>

      <div className="lg:hidden">
        <button
          type="button"
          className="w-full rounded-lg border border-slate-600 bg-slate-800 px-4 py-2 text-left font-medium"
          onClick={() => setFiltersOpen((o) => !o)}
        >
          {t('filters')} {filtersOpen ? '▲' : '▼'}
        </button>
        {filtersOpen && <div className="mt-3 rounded-lg border border-slate-700 p-4">{filterPanel}</div>}
      </div>
      <div className="hidden rounded-lg border border-slate-700 p-4 lg:block">{filterPanel}</div>

      {standings && standings.podium.length > 0 && (
        <section>
          <h2 className="mb-3 text-sm font-semibold uppercase tracking-wide text-slate-400">
            {t('podium')}
          </h2>
          <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {standings.podium.map((m) => (
              <Link
                key={m.member_id}
                to={`/members/${m.member_id}`}
                className="rounded-xl border border-slate-700 bg-gradient-to-br from-slate-800/80 to-slate-900 p-4 hover:border-emerald-600/60"
              >
                <div className="text-3xl font-bold text-emerald-400">#{m.rank}</div>
                <div className="mt-1 text-lg font-medium">{m.roster_name}</div>
                <div className="text-slate-400">
                  {t('rating')}: {m.club_rating}
                  {m.movement != null && (
                    <span className="ml-2 text-emerald-300">
                      ({m.movement > 0 ? '+' : ''}
                      {m.movement})
                    </span>
                  )}
                </div>
              </Link>
            ))}
          </div>
        </section>
      )}

      {caps?.can_edit && (
        <OrganizerPanel
          seasonId={activeSeason}
          groups={groups}
          onNoticeSaved={() => qc.invalidateQueries({ queryKey: ['notice'] })}
          onClaimsChanged={() => qc.invalidateQueries({ queryKey: ['pending-claims'] })}
          onRosterSaved={() => qc.invalidateQueries({ queryKey: ['standings'] })}
          pendingClaims={pendingClaims as { id: string; member_name?: string }[] | undefined}
        />
      )}

      <div className="overflow-x-auto rounded-lg border border-slate-700">
        <table className="min-w-full text-left text-sm">
          <thead className="bg-slate-800/80 text-slate-400">
            <tr>
              <th className="px-3 py-2">{t('rank')}</th>
              <th className="px-3 py-2">Hội viên</th>
              <th className="px-3 py-2">{t('rating')}</th>
              <th className="px-3 py-2">{t('movement')}</th>
              <th className="px-3 py-2">{t('group')}</th>
            </tr>
          </thead>
          <tbody>
            {standings?.members.map((m) => (
              <tr key={m.member_id} className="border-t border-slate-800 hover:bg-slate-800/40">
                <td className="px-3 py-2 font-mono">{m.rank}</td>
                <td className="px-3 py-2">
                  <Link className="text-emerald-400 hover:underline" to={`/members/${m.member_id}`}>
                    {m.roster_name}
                  </Link>
                </td>
                <td className="px-3 py-2">{m.club_rating}</td>
                <td className="px-3 py-2">
                  {m.movement == null ? '—' : `${m.movement > 0 ? '+' : ''}${m.movement}`}
                </td>
                <td className="px-3 py-2">{m.group?.short_code ?? m.group?.name ?? '—'}</td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function PageHeading({
  title,
  count,
  label,
}: {
  title: string;
  count?: number;
  label: string;
}) {
  return (
    <div>
      <h1 className="text-2xl font-bold">{title}</h1>
      {count != null && (
        <p className="text-sm text-slate-400">
          {label}: {count}
        </p>
      )}
    </div>
  );
}

function OrganizerPanel({
  seasonId,
  groups,
  pendingClaims,
  onNoticeSaved,
  onClaimsChanged,
  onRosterSaved,
}: {
  seasonId: string;
  groups?: { id: string; name: string }[];
  pendingClaims?: { id: string; member_name?: string }[];
  onNoticeSaved: () => void;
  onClaimsChanged: () => void;
  onRosterSaved: () => void;
}) {
  const { t } = useI18n();
  const [noticeText, setNoticeText] = useState('');
  const [rosterName, setRosterName] = useState('');
  const [rosterRating, setRosterRating] = useState('');
  if (!pendingClaims) return null;

  return (
    <details className="rounded-lg border border-slate-700 p-4">
      <summary className="cursor-pointer font-medium text-slate-200">{t('organizer_tools')}</summary>
      <div className="mt-4 space-y-4">
        <FieldLabel title={t('edit_notice')}>
          <textarea
            className="mt-1 w-full rounded border border-slate-600 bg-slate-800 p-2 text-sm"
            rows={2}
            value={noticeText}
            onChange={(e) => setNoticeText(e.target.value)}
          />
          <button
            type="button"
            className="mt-2 rounded bg-emerald-700 px-3 py-1 text-sm hover:bg-emerald-600"
            onClick={async () => {
              await setNotice(noticeText);
              setNoticeText('');
              onNoticeSaved();
            }}
          >
            {t('edit_notice')}
          </button>
        </FieldLabel>
        <FieldLabel title="Thêm / cập nhật hội viên (mùa mở)">
          <input
            className="mt-1 w-full rounded border border-slate-600 bg-slate-800 px-2 py-1 text-sm"
            placeholder={t('sort_name')}
            value={rosterName}
            onChange={(e) => setRosterName(e.target.value)}
          />
          <input
            type="number"
            className="mt-2 w-full rounded border border-slate-600 bg-slate-800 px-2 py-1 text-sm"
            placeholder={t('rating')}
            value={rosterRating}
            onChange={(e) => setRosterRating(e.target.value)}
          />
          <button
            type="button"
            className="mt-2 rounded bg-slate-700 px-3 py-1 text-sm hover:bg-slate-600"
            onClick={async () => {
              await upsertMember({
                season_id: seasonId,
                roster_name: rosterName,
                gender: 'unspecified',
                club_rating: rosterRating ? Number(rosterRating) : null,
                group_id: groups?.[0]?.id,
              });
              setRosterName('');
              setRosterRating('');
              onRosterSaved();
            }}
          >
            Lưu
          </button>
        </FieldLabel>
        {pendingClaims.length > 0 && (
          <div>
            <h3 className="text-sm font-semibold text-slate-300">{t('pending_claims')}</h3>
            <ul className="mt-2 space-y-2">
              {pendingClaims.map((c) => (
                <li key={c.id} className="flex flex-wrap items-center gap-2 text-sm">
                  <span>{c.member_name}</span>
                  <button
                    type="button"
                    className="rounded bg-emerald-800 px-2 py-0.5"
                    onClick={async () => {
                      await decideClaim(c.id, true);
                      onClaimsChanged();
                    }}
                  >
                    {t('accept')}
                  </button>
                  <button
                    type="button"
                    className="rounded bg-slate-700 px-2 py-0.5"
                    onClick={async () => {
                      await decideClaim(c.id, false);
                      onClaimsChanged();
                    }}
                  >
                    {t('refuse')}
                  </button>
                </li>
              ))}
            </ul>
          </div>
        )}
      </div>
    </details>
  );
}

function FieldLabel({ title, children }: { title: string; children: ReactNode }) {
  return (
    <label className="block text-sm text-slate-300">
      {title}
      {children}
    </label>
  );
}