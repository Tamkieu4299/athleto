import React from 'react';

import type { DashboardVenueSummary } from '../../shared/dashboardData';

const venues: DashboardVenueSummary[] = [
  { name: 'Metropolitan Arena', courts: 4, occupancy: '82%', next: 'Training class at 6:00 PM' },
  { name: 'Sunset Park Courts', courts: 3, occupancy: '64%', next: 'Open match at 6:30 PM' },
  { name: 'Riverside Center', courts: 2, occupancy: '48%', next: 'Approval queue pending' },
];

export function VenueCalendar({ venues: items = venues }: { venues?: DashboardVenueSummary[] }) {
  return (
    <div style={{ display: 'grid', gap: 12 }}>
      {items.map((venue) => (
        <article key={venue.name} style={venueCardStyle}>
          <div style={{ display: 'flex', justifyContent: 'space-between', gap: 16, alignItems: 'start' }}>
            <div>
              <h3 style={titleStyle}>{venue.name}</h3>
              <p style={metaStyle}>{venue.courts} courts · {venue.occupancy} occupied</p>
            </div>
            <span style={badgeStyle}>Live</span>
          </div>

          <div style={{ marginTop: 12 }}>
            <div style={progressMetaRowStyle}>
              <span style={{ color: '#5b6574', fontSize: 12, fontWeight: 700 }}>Next up</span>
              <span style={{ color: '#003ec7', fontSize: 12, fontWeight: 700 }}>{venue.next}</span>
            </div>
            <div style={progressTrackStyle}>
              <div style={{ ...progressFillStyle, width: venue.occupancy }} />
            </div>
          </div>
        </article>
      ))}
    </div>
  );
}

const venueCardStyle: React.CSSProperties = {
  border: '1px solid #e5e9f2',
  borderRadius: 18,
  padding: 18,
  background: 'linear-gradient(180deg, #ffffff 0%, #fbfcfe 100%)',
};

const titleStyle: React.CSSProperties = {
  margin: 0,
  fontSize: 16,
};

const metaStyle: React.CSSProperties = {
  margin: '6px 0 0',
  color: '#5b6574',
};

const badgeStyle: React.CSSProperties = {
  padding: '6px 10px',
  borderRadius: 999,
  background: '#e3e8ff',
  color: '#003ec7',
  fontSize: 12,
  fontWeight: 700,
};

const progressMetaRowStyle: React.CSSProperties = {
  display: 'flex',
  justifyContent: 'space-between',
  marginBottom: 8,
};

const progressTrackStyle: React.CSSProperties = {
  height: 10,
  borderRadius: 999,
  background: '#eceef0',
  overflow: 'hidden',
};

const progressFillStyle: React.CSSProperties = {
  height: '100%',
  borderRadius: 999,
  background: 'linear-gradient(90deg, #003ec7 0%, #0052ff 100%)',
};
