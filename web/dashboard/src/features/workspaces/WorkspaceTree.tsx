import React from 'react';

import type { DashboardWorkspaceNode } from '../../shared/dashboardData';

const nodes: DashboardWorkspaceNode[] = [
  {
    label: 'Coach Workspace',
    tone: '#003ec7',
    children: ['Training blocks', 'Attendee roster', 'Class approvals'],
  },
  {
    label: 'Venue Workspace',
    tone: '#005a3c',
    children: ['Court inventory', 'Booking calendar', 'Availability sync'],
  },
  {
    label: 'Club Workspace',
    tone: '#0d1c2f',
    children: ['Session feed', 'Chat thread', 'Review history'],
  },
];

export function WorkspaceTree({ nodes: items = nodes }: { nodes?: DashboardWorkspaceNode[] }) {
  return (
    <div style={{ display: 'grid', gap: 12 }}>
      {items.map((node) => (
        <article key={node.label} style={nodeCardStyle}>
          <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12, alignItems: 'center' }}>
            <strong>{node.label}</strong>
            <span style={toneChipStyle(node.tone)} />
          </div>
          <div style={childWrapStyle}>
            {node.children.map((child) => (
              <span key={child} style={childChipStyle}>
                {child}
              </span>
            ))}
          </div>
        </article>
      ))}
    </div>
  );
}

const nodeCardStyle: React.CSSProperties = {
  border: '1px solid #e5e9f2',
  borderRadius: 18,
  padding: 16,
  background: '#ffffff',
};

const childWrapStyle: React.CSSProperties = {
  display: 'flex',
  flexWrap: 'wrap',
  gap: 8,
  marginTop: 12,
};

const childChipStyle: React.CSSProperties = {
  padding: '6px 10px',
  borderRadius: 999,
  background: '#f2f4f6',
  color: '#0d1c2f',
  fontSize: 12,
  fontWeight: 600,
};

const toneChipStyle = (tone: string): React.CSSProperties => ({
  width: 12,
  height: 12,
  borderRadius: 999,
  background: tone,
});
