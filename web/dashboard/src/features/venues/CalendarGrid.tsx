import React from 'react';

import type { DashboardAvailabilityRow } from '../../shared/dashboardData';

const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const defaultRows: DashboardAvailabilityRow[] = [
  { court: 'Court A', slots: ['Open', 'Open', 'Booked', 'Booked', 'Open', 'Open', 'Open'] },
  { court: 'Court B', slots: ['Open', 'Pending', 'Pending', 'Booked', 'Open', 'Open', 'Open'] },
  { court: 'Court C', slots: ['Booked', 'Booked', 'Open', 'Open', 'Open', 'Maintenance', 'Open'] },
];

export function CalendarGrid({ rows = defaultRows }: { rows?: DashboardAvailabilityRow[] }) {
  return (
    <div style={{ display: 'grid', gap: 16 }}>
      <div style={summaryRowStyle}>
        <SummaryChip label="Open" value="14" tone="green" />
        <SummaryChip label="Pending" value="3" tone="blue" />
        <SummaryChip label="Booked" value="10" tone="slate" />
        <SummaryChip label="Maintenance" value="1" tone="amber" />
      </div>

      <div style={{ overflowX: 'auto' }}>
        <div style={{ minWidth: 760 }}>
          <div style={gridHeaderStyle}>
            <div style={courtHeaderCellStyle}>Court</div>
            {days.map((day) => (
              <div key={day} style={dayHeaderCellStyle}>
                {day}
              </div>
            ))}
          </div>

          <div style={{ display: 'grid', gap: 10 }}>
            {rows.map((row) => (
              <div key={row.court} style={gridRowStyle}>
                <div style={courtNameCellStyle}>{row.court}</div>
                {row.slots.map((slot, index) => (
                  <div key={`${row.court}-${index}`} style={slotCellStyle(slot)}>
                    {slot}
                  </div>
                ))}
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}

function SummaryChip({ label, value, tone }: { label: string; value: string; tone: 'green' | 'blue' | 'slate' | 'amber' }) {
  return (
    <div style={summaryChipStyle(tone)}>
      <strong style={{ fontSize: 20 }}>{value}</strong>
      <span style={{ fontSize: 12, color: '#5b6574' }}>{label}</span>
    </div>
  );
}

function slotCellStyle(slot: string): React.CSSProperties {
  const palette: Record<string, React.CSSProperties> = {
    Open: { background: '#eaf8f2', color: '#005a3c' },
    Pending: { background: '#e3e8ff', color: '#003ec7' },
    Booked: { background: '#f2f4f6', color: '#3b4252' },
    Maintenance: { background: '#fff2d9', color: '#8a5b00' },
  };

  return {
    ...gridSlotCellStyle,
    ...(palette[slot] ?? palette.Booked),
  };
}

const summaryRowStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: 'repeat(4, minmax(0, 1fr))',
  gap: 12,
};

const summaryChipStyle = (tone: 'green' | 'blue' | 'slate' | 'amber'): React.CSSProperties => {
  const colors = {
    green: { bg: '#eaf8f2', fg: '#005a3c' },
    blue: { bg: '#e3e8ff', fg: '#003ec7' },
    slate: { bg: '#f2f4f6', fg: '#0d1c2f' },
    amber: { bg: '#fff2d9', fg: '#8a5b00' },
  } as const;

  return {
    display: 'flex',
    flexDirection: 'column' as const,
    gap: 4,
    padding: 14,
    borderRadius: 16,
    border: '1px solid #e5e9f2',
    background: colors[tone].bg,
    color: colors[tone].fg,
  };
};

const gridHeaderStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: '180px repeat(7, minmax(0, 1fr))',
  gap: 10,
  marginBottom: 10,
};

const courtHeaderCellStyle: React.CSSProperties = {
  padding: '12px 14px',
  fontSize: 12,
  fontWeight: 700,
  letterSpacing: 0.6,
  color: '#5b6574',
  textTransform: 'uppercase',
};

const dayHeaderCellStyle: React.CSSProperties = {
  ...courtHeaderCellStyle,
  textAlign: 'center',
};

const gridRowStyle: React.CSSProperties = {
  display: 'grid',
  gridTemplateColumns: '180px repeat(7, minmax(0, 1fr))',
  gap: 10,
};

const courtNameCellStyle: React.CSSProperties = {
  padding: '14px',
  borderRadius: 16,
  border: '1px solid #e5e9f2',
  background: '#ffffff',
  fontWeight: 700,
};

const gridSlotCellStyle: React.CSSProperties = {
  padding: '14px 10px',
  borderRadius: 16,
  border: '1px solid #e5e9f2',
  textAlign: 'center',
  fontSize: 13,
  fontWeight: 700,
};
