import React from 'react';

import type { DashboardApprovalItem } from '../../shared/dashboardData';

const approvals: DashboardApprovalItem[] = [
  { name: 'Court B / 09:30', user: 'Nadia K.', status: 'Pending', note: 'Tennis · intermediate', color: '#003ec7' },
  { name: 'Session / 18:00', user: 'Leo P.', status: 'Approved', note: 'Basketball · pro', color: '#005a3c' },
  { name: 'Class / Sat 10:00', user: 'Coach Maya', status: 'Pending', note: 'Strength training', color: '#0d1c2f' },
];

export function BookingApprovals({ approvals: items = approvals }: { approvals?: DashboardApprovalItem[] }) {
  return (
    <div style={{ display: 'grid', gap: 12 }}>
      {items.map((item) => (
        <article key={`${item.name}-${item.user}`} style={approvalCardStyle}>
          <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
            <div>
              <strong style={{ display: 'block', marginBottom: 4 }}>{item.name}</strong>
              <span style={{ color: '#5b6574', fontSize: 13 }}>{item.user}</span>
            </div>
            <span style={pillStyle(item.status === 'Pending' ? '#e3e8ff' : '#eaf8f2', item.color)}>
              {item.status}
            </span>
          </div>

          <p style={{ ...noteStyle, marginTop: 10 }}>{item.note}</p>

          <div style={{ display: 'flex', gap: 10, marginTop: 14 }}>
            <button style={secondaryButtonStyle}>Review</button>
            <button style={primaryButtonStyle}>Approve</button>
          </div>
        </article>
      ))}
    </div>
  );
}

const approvalCardStyle: React.CSSProperties = {
  border: '1px solid #e5e9f2',
  borderRadius: 18,
  padding: 16,
  background: '#ffffff',
};

const noteStyle: React.CSSProperties = {
  color: '#5b6574',
  fontSize: 13,
  lineHeight: 1.45,
};

const pillStyle = (background: string, color: string): React.CSSProperties => ({
  display: 'inline-flex',
  alignItems: 'center',
  padding: '6px 10px',
  borderRadius: 999,
  background,
  color,
  fontSize: 12,
  fontWeight: 700,
});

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
