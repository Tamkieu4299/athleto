import React from 'react';

import type { DashboardAgendaItem } from '../../shared/dashboardData';

const agenda: DashboardAgendaItem[] = [
  { time: '08:00', label: 'Sync venue calendars', tone: '#003ec7' },
  { time: '10:00', label: 'Approve pending bookings', tone: '#005a3c' },
  { time: '13:00', label: 'Publish class roster', tone: '#0d1c2f' },
  { time: '17:00', label: 'Review coach workspace', tone: '#8a5b00' },
];

export function WorkspaceScheduler({ agenda: items = agenda }: { agenda?: DashboardAgendaItem[] }) {
  return (
    <div style={{ display: 'grid', gap: 12 }}>
      <div style={heroCardStyle}>
        <strong>Workspace schedule</strong>
        <p style={{ margin: '6px 0 0', color: '#5b6574' }}>
          Coordinate coaching, venue, and club operations from a single reusable flow.
        </p>
      </div>

      {items.map((item) => (
        <div key={item.time} style={agendaRowStyle}>
          <span style={timeStyle}>{item.time}</span>
          <div style={agendaCardStyle}>
            <span style={agendaToneStyle(item.tone)} />
            <strong>{item.label}</strong>
          </div>
        </div>
      ))}
    </div>
  );
}

const heroCardStyle: React.CSSProperties = {
  padding: 16,
  borderRadius: 18,
  background: '#f7f9fb',
  border: '1px solid #e5e9f2',
};

const agendaRowStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: '72px 1fr',
  gap: 12,
  alignItems: 'center',
};

const timeStyle: React.CSSProperties = {
  color: '#5b6574',
  fontSize: 13,
  fontWeight: 700,
};

const agendaCardStyle: React.CSSProperties = {
  display: 'flex',
  alignItems: 'center',
  gap: 10,
  padding: '14px 16px',
  borderRadius: 16,
  border: '1px solid #e5e9f2',
  background: '#ffffff',
};

const agendaToneStyle = (tone: string): React.CSSProperties => ({
  width: 10,
  height: 10,
  borderRadius: 999,
  background: tone,
});
