export type DashboardMetric = {
  label: string;
  value: string;
  tone: string;
};

export type DashboardAvailabilityRow = {
  court: string;
  slots: string[];
};

export type DashboardVenueSummary = {
  name: string;
  courts: number;
  occupancy: string;
  next: string;
};

export type DashboardApprovalItem = {
  name: string;
  user: string;
  status: string;
  note: string;
  color: string;
};

export type DashboardClassItem = {
  title: string;
  time: string;
  coach: string;
  seats: string;
};

export type DashboardWorkspaceNode = {
  label: string;
  tone: string;
  children: string[];
};

export type DashboardAgendaItem = {
  time: string;
  label: string;
  tone: string;
};

export type DashboardSummary = {
  metrics: DashboardMetric[];
  court_availability: DashboardAvailabilityRow[];
  venues: DashboardVenueSummary[];
  approvals: DashboardApprovalItem[];
  classes: DashboardClassItem[];
  workspace_tree: DashboardWorkspaceNode[];
  agenda: DashboardAgendaItem[];
};

export const dashboardFallbackSummary: DashboardSummary = {
  metrics: [
    { label: 'Open courts', value: '12', tone: '#003ec7' },
    { label: 'Pending approvals', value: '7', tone: '#005a3c' },
    { label: 'Upcoming classes', value: '18', tone: '#0d1c2f' },
  ],
  court_availability: [
    { court: 'Court A', slots: ['Open', 'Open', 'Booked', 'Booked', 'Open', 'Open', 'Open'] },
    { court: 'Court B', slots: ['Open', 'Pending', 'Pending', 'Booked', 'Open', 'Open', 'Open'] },
    { court: 'Court C', slots: ['Booked', 'Booked', 'Open', 'Open', 'Open', 'Maintenance', 'Open'] },
  ],
  venues: [
    { name: 'Metropolitan Arena', courts: 4, occupancy: '82%', next: 'Training class at 6:00 PM' },
    { name: 'Sunset Park Courts', courts: 3, occupancy: '64%', next: 'Open match at 6:30 PM' },
    { name: 'Riverside Center', courts: 2, occupancy: '48%', next: 'Approval queue pending' },
  ],
  approvals: [
    { name: 'Court B / 09:30', user: 'Nadia K.', status: 'Pending', note: 'Tennis · intermediate', color: '#003ec7' },
    { name: 'Session / 18:00', user: 'Leo P.', status: 'Approved', note: 'Basketball · pro', color: '#005a3c' },
    { name: 'Class / Sat 10:00', user: 'Coach Maya', status: 'Pending', note: 'Strength training', color: '#0d1c2f' },
  ],
  classes: [
    { title: 'Beginner Fundamentals', time: 'Mon 18:00', coach: 'Coach Maya', seats: '10/12' },
    { title: 'Strength Circuit', time: 'Wed 19:00', coach: 'Coach Ben', seats: '8/10' },
    { title: 'Advanced Match Play', time: 'Sat 10:00', coach: 'Coach Leo', seats: '6/8' },
  ],
  workspace_tree: [
    { label: 'Coach Workspace', tone: '#003ec7', children: ['Training blocks', 'Attendee roster', 'Class approvals'] },
    { label: 'Venue Workspace', tone: '#005a3c', children: ['Court inventory', 'Booking calendar', 'Availability sync'] },
    { label: 'Club Workspace', tone: '#0d1c2f', children: ['Session feed', 'Chat thread', 'Review history'] },
  ],
  agenda: [
    { time: '08:00', label: 'Sync venue calendars', tone: '#003ec7' },
    { time: '10:00', label: 'Approve pending bookings', tone: '#005a3c' },
    { time: '13:00', label: 'Publish class roster', tone: '#0d1c2f' },
    { time: '17:00', label: 'Review coach workspace', tone: '#8a5b00' },
  ],
};

function normalizeSummary(data: Partial<DashboardSummary>): DashboardSummary {
  return {
    metrics: data.metrics ?? dashboardFallbackSummary.metrics,
    court_availability: data.court_availability ?? dashboardFallbackSummary.court_availability,
    venues: data.venues ?? dashboardFallbackSummary.venues,
    approvals: data.approvals ?? dashboardFallbackSummary.approvals,
    classes: data.classes ?? dashboardFallbackSummary.classes,
    workspace_tree: data.workspace_tree ?? dashboardFallbackSummary.workspace_tree,
    agenda: data.agenda ?? dashboardFallbackSummary.agenda,
  };
}

export async function loadDashboardSummary(): Promise<DashboardSummary> {
  const apiBase = (import.meta.env.VITE_API_BASE_URL ?? 'http://localhost:8000').replace(/\/$/, '');
  const endpoint = `${apiBase}/api/v1/dashboard/summary`;

  try {
    const response = await fetch(endpoint);
    if (!response.ok) {
      throw new Error(`Dashboard summary request failed with ${response.status}`);
    }
    const data = (await response.json()) as Partial<DashboardSummary>;
    return normalizeSummary(data);
  } catch {
    return dashboardFallbackSummary;
  }
}
