import React from 'react';

import type { DashboardClassItem } from '../../shared/dashboardData';

const classes: DashboardClassItem[] = [
  { title: 'Beginner Fundamentals', time: 'Mon 18:00', coach: 'Coach Maya', seats: '10/12' },
  { title: 'Strength Circuit', time: 'Wed 19:00', coach: 'Coach Ben', seats: '8/10' },
  { title: 'Advanced Match Play', time: 'Sat 10:00', coach: 'Coach Leo', seats: '6/8' },
];

export function ClassScheduler({ classes: items = classes }: { classes?: DashboardClassItem[] }) {
  return (
    <div style={{ display: 'grid', gap: 12 }}>
      <div style={heroCardStyle}>
        <div style={heroLabelStyle}>Class publishing</div>
        <strong style={{ fontSize: 20 }}>Schedule reusable training blocks</strong>
        <p style={{ margin: '6px 0 0', color: '#5b6574', lineHeight: 1.5 }}>
          Publish sessions once and reuse the same coach, venue, and attendee flow across the workspace.
        </p>
      </div>

      {items.map((item) => (
        <article key={item.title} style={classCardStyle}>
          <div style={{ display: 'flex', justifyContent: 'space-between', gap: 16 }}>
            <div>
              <strong style={{ display: 'block', marginBottom: 4 }}>{item.title}</strong>
              <span style={metaStyle}>{item.coach} · {item.time}</span>
            </div>
            <span style={seatStyle}>{item.seats}</span>
          </div>

          <div style={{ marginTop: 14, display: 'flex', gap: 10 }}>
            <button style={secondaryButtonStyle}>Edit</button>
            <button style={primaryButtonStyle}>Publish</button>
          </div>
        </article>
      ))}
    </div>
  );
}

const heroCardStyle: React.CSSProperties = {
  borderRadius: 20,
  padding: 18,
  background: 'linear-gradient(135deg, #003ec7 0%, #0052ff 100%)',
  color: '#ffffff',
};

const heroLabelStyle: React.CSSProperties = {
  display: 'inline-flex',
  marginBottom: 10,
  padding: '6px 10px',
  borderRadius: 999,
  background: 'rgba(255,255,255,0.16)',
  fontSize: 12,
  fontWeight: 700,
  letterSpacing: 0.4,
  textTransform: 'uppercase',
};

const classCardStyle: React.CSSProperties = {
  border: '1px solid #e5e9f2',
  borderRadius: 18,
  padding: 16,
  background: '#ffffff',
};

const metaStyle: React.CSSProperties = {
  color: '#5b6574',
  fontSize: 13,
};

const seatStyle: React.CSSProperties = {
  alignSelf: 'start',
  padding: '6px 10px',
  borderRadius: 999,
  background: '#e3e8ff',
  color: '#003ec7',
  fontSize: 12,
  fontWeight: 700,
};

const secondaryButtonStyle: React.CSSProperties = {
  flex: 1,
  borderRadius: 14,
  border: '1px solid #c3c5d9',
  padding: '10px 14px',
  background: '#f7f9fb',
  color: '#0d1c2f',
  fontWeight: 700,
};

const primaryButtonStyle: React.CSSProperties = {
  flex: 1,
  borderRadius: 14,
  border: '1px solid #003ec7',
  padding: '10px 14px',
  background: '#003ec7',
  color: '#ffffff',
  fontWeight: 700,
};
