import React, { useEffect, useState } from 'react';
import { BookingApprovals } from './features/bookings/BookingApprovals';
import { ClassScheduler } from './features/classes/ClassScheduler';
import { CalendarGrid } from './features/venues/CalendarGrid';
import { VenueCalendar } from './features/venues/VenueCalendar';
import { WorkspaceScheduler } from './features/workspaces/WorkspaceScheduler';
import { WorkspaceTree } from './features/workspaces/WorkspaceTree';
import { dashboardFallbackSummary, loadDashboardSummary, type DashboardSummary } from './shared/dashboardData';

export function Dashboard() {
  const [summary, setSummary] = useState<DashboardSummary>(dashboardFallbackSummary);

  useEffect(() => {
    let active = true;
    void loadDashboardSummary().then((data) => {
      if (active) {
        setSummary(data);
      }
    });
    return () => {
      active = false;
    };
  }, []);

  return (
    <main
      style={{
        minHeight: '100vh',
        padding: 24,
        fontFamily: 'Inter, system-ui, sans-serif',
        background: 'radial-gradient(circle at top left, #eef3ff 0%, #f7f9fb 35%, #ffffff 100%)',
      }}
    >
      <header style={heroStyle}>
        <div style={{ display: 'grid', gap: 12 }}>
          <span style={eyebrowStyle}>Athleto operator console</span>
          <h1 style={{ margin: 0, fontSize: 34, lineHeight: 1.05 }}>
            Coaching & Venue Management Workspace
          </h1>
          <p style={{ margin: 0, color: '#5b6574', maxWidth: 760, lineHeight: 1.55 }}>
          Manage courts, approve bookings, and publish classes from one shared workspace.
          </p>
        </div>

        <div style={statsGridStyle}>
          {summary.metrics.map((metric) => (
            <StatCard key={metric.label} label={metric.label} value={metric.value} tone={metric.tone} />
          ))}
        </div>
      </header>

      <div style={layoutStyle}>
        <aside style={sideRailStyle}>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Workspace Tree</h2>
            <WorkspaceTree nodes={summary.workspace_tree} />
          </section>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Approvals</h2>
            <BookingApprovals approvals={summary.approvals} />
          </section>
        </aside>

        <section style={contentStyle}>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Court Availability</h2>
            <CalendarGrid rows={summary.court_availability} />
          </section>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Venue Calendar</h2>
            <VenueCalendar venues={summary.venues} />
          </section>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Class Scheduling</h2>
            <ClassScheduler classes={summary.classes} />
          </section>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Workspace Scheduling</h2>
            <WorkspaceScheduler agenda={summary.agenda} />
          </section>
          <section style={panelStyle}>
            <h2 style={sectionTitleStyle}>Availability Snapshot</h2>
            <div style={{ display: 'grid', gap: 12 }}>
              {summary.court_availability.map((slot) => (
                <article key={slot.court} style={slotStyle}>
                  <strong>{slot.court}</strong>
                  <div>{slot.slots.join(' · ')}</div>
                  <div style={{ color: '#5b6574' }}>Live from the dashboard summary endpoint</div>
                </article>
              ))}
            </div>
          </section>
        </section>
      </div>
    </main>
  );
}

const panelStyle: React.CSSProperties = {
  background: '#fff',
  border: '1px solid #e5e9f2',
  borderRadius: 16,
  padding: 20,
  boxShadow: '0 10px 30px rgba(17, 24, 39, 0.05)',
};

const sectionTitleStyle: React.CSSProperties = {
  marginTop: 0,
  marginBottom: 12,
  fontSize: 18,
};

const slotStyle: React.CSSProperties = {
  border: '1px solid #e5e9f2',
  borderRadius: 12,
  padding: 16,
  background: '#fdfefe',
};

function StatCard({ label, value, tone }: { label: string; value: string; tone: string }) {
  return (
    <article style={{ ...panelStyle, borderTop: `4px solid ${tone}`, padding: 16 }}>
      <strong style={{ fontSize: 28, display: 'block', marginBottom: 4 }}>{value}</strong>
      <span style={{ color: '#5b6574' }}>{label}</span>
    </article>
  );
}

const heroStyle: React.CSSProperties = {
  display: 'grid',
  gap: 20,
  marginBottom: 24,
  padding: 24,
  borderRadius: 24,
  background: 'rgba(255,255,255,0.8)',
  border: '1px solid #e5e9f2',
  boxShadow: '0 20px 45px rgba(17, 24, 39, 0.06)',
};

const eyebrowStyle: React.CSSProperties = {
  display: 'inline-flex',
  alignSelf: 'start',
  padding: '6px 10px',
  borderRadius: 999,
  background: '#e3e8ff',
  color: '#003ec7',
  fontSize: 12,
  fontWeight: 700,
  letterSpacing: 0.8,
  textTransform: 'uppercase',
};

const statsGridStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: 'repeat(auto-fit, minmax(180px, 1fr))',
  gap: 12,
};

const layoutStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: 'minmax(260px, 320px) minmax(0, 1fr)',
  gap: 24,
  alignItems: 'start',
};

const sideRailStyle: React.CSSProperties = {
  display: 'grid',
  gap: 16,
  position: 'sticky',
  top: 24,
};

const contentStyle: React.CSSProperties = {
  display: 'grid',
  gap: 16,
};
