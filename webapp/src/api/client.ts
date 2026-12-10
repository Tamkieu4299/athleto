const API_BASE = import.meta.env.VITE_API_BASE ?? '/api/v1';

export type Season = {
  id: string;
  name: string;
  status: string;
  is_open: boolean;
};

export type Group = {
  id: string;
  name: string;
  short_code?: string | null;
};

export type StandingsMember = {
  member_id: string;
  roster_name: string;
  gender: string;
  veteran: boolean;
  group: Group | null;
  club_rating: number;
  opening_rating: number | null;
  movement: number | null;
  rank: number;
  avatar_url: string | null;
};

export type Standings = {
  season_id: string;
  member_count: number;
  podium: StandingsMember[];
  members: StandingsMember[];
};

export type MemberPublic = {
  id: string;
  roster_name: string;
  gender: string;
  veteran: boolean;
  group: Group | null;
  avatar_url: string | null;
  seasons: {
    season_id: string;
    season_name: string;
    club_rating: number | null;
    withdrawn: boolean;
  }[];
};

export type Notice = {
  text: string;
  version: string;
};

export type Capabilities = {
  can_edit: boolean;
  is_admin: boolean;
};

function authHeaders(): HeadersInit {
  const token = localStorage.getItem('athleto_token');
  return token ? { Authorization: `Bearer ${token}` } : {};
}

async function parseJson<T>(res: Response): Promise<T> {
  if (!res.ok) {
    const body = await res.json().catch(() => ({}));
    throw new Error(body.detail ?? res.statusText);
  }
  if (res.status === 204) {
    return undefined as T;
  }
  return res.json();
}

export async function fetchClubSummary(): Promise<{ display_name: string }> {
  return parseJson(await fetch(`${API_BASE}/club/summary`));
}

export async function fetchSeasons(): Promise<Season[]> {
  return parseJson(await fetch(`${API_BASE}/club/seasons`));
}

export async function fetchGroups(): Promise<Group[]> {
  return parseJson(await fetch(`${API_BASE}/club/groups`));
}

export type StandingsQuery = {
  season_id: string;
  gender?: string;
  group_id?: string;
  veteran?: boolean;
  rating_min?: number;
  rating_max?: number;
  moved_only?: boolean;
  search?: string;
  sort?: string;
};

export async function fetchStandings(q: StandingsQuery): Promise<Standings> {
  const params = new URLSearchParams({ season_id: q.season_id });
  if (q.gender) params.set('gender', q.gender);
  if (q.group_id) params.set('group_id', q.group_id);
  if (q.veteran !== undefined) params.set('veteran', String(q.veteran));
  if (q.rating_min != null) params.set('rating_min', String(q.rating_min));
  if (q.rating_max != null) params.set('rating_max', String(q.rating_max));
  if (q.moved_only) params.set('moved_only', 'true');
  if (q.search) params.set('search', q.search);
  if (q.sort) params.set('sort', q.sort);
  return parseJson(await fetch(`${API_BASE}/club/standings?${params}`));
}

export async function fetchMember(id: string): Promise<MemberPublic> {
  return parseJson(await fetch(`${API_BASE}/club/members/${id}`));
}

export async function fetchNotice(): Promise<Notice | null> {
  const res = await fetch(`${API_BASE}/club/notice`);
  if (res.status === 204) return null;
  const text = await res.text();
  if (!text) return null;
  return JSON.parse(text);
}

export async function fetchCapabilities(): Promise<Capabilities> {
  return parseJson(
    await fetch(`${API_BASE}/club/me/capabilities`, { headers: authHeaders() }),
  );
}

export async function login(email: string, password: string) {
  const data = await parseJson<{
    access_token: string;
    user: { id: string; email: string; role: string };
  }>(
    await fetch(`${API_BASE}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ email, password }),
    }),
  );
  localStorage.setItem('athleto_token', data.access_token);
  return data;
}

export function logout() {
  localStorage.removeItem('athleto_token');
}

export async function submitClaim(memberId: string) {
  return parseJson(
    await fetch(`${API_BASE}/club/claims`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...authHeaders() },
      body: JSON.stringify({ member_id: memberId }),
    }),
  );
}

export async function upsertMember(body: Record<string, unknown>) {
  return parseJson(
    await fetch(`${API_BASE}/club/members`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...authHeaders() },
      body: JSON.stringify(body),
    }),
  );
}

export async function setNotice(text: string) {
  return parseJson(
    await fetch(`${API_BASE}/club/notice`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json', ...authHeaders() },
      body: JSON.stringify({ text }),
    }),
  );
}

export async function fetchPendingClaims() {
  return parseJson(
    await fetch(`${API_BASE}/club/claims/pending`, { headers: authHeaders() }),
  );
}

export async function decideClaim(claimId: string, accept: boolean) {
  return parseJson(
    await fetch(`${API_BASE}/club/claims/${claimId}/decide`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', ...authHeaders() },
      body: JSON.stringify({ accept }),
    }),
  );
}