import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class SessionPage extends ConsumerWidget {
  const SessionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? const [
      {'title': 'Open Match', 'sport_type': 'Basketball', 'skill_level': 'Intermediate', 'approval_mode': 'auto_accept', 'status': 'open'},
      {'title': 'Club Session', 'sport_type': 'Running', 'skill_level': 'All levels', 'approval_mode': 'manual_verify', 'status': 'open'},
      {'title': 'Coach Class', 'sport_type': 'Tennis', 'skill_level': 'Advanced', 'approval_mode': 'manual_verify', 'status': 'scheduled'},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Title(),
        const SizedBox(height: 16),
        const _HostCard(),
        const SizedBox(height: 12),
        ...sessions.map(
          (session) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _SessionCard(
              title: session['title']?.toString() ?? 'Session',
              meta: '${session['sport_type']?.toString() ?? ''} · ${session['skill_level']?.toString() ?? ''} · ${session['approval_mode']?.toString() ?? ''}',
              accent: session['approval_mode']?.toString() == 'auto_accept' ? const Color(0xFF005A3C) : const Color(0xFF003EC7),
            ),
          ),
        ),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Host Session',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Create a club, session, or match and let others join instantly or by review.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }
}

class _HostCard extends StatelessWidget {
  const _HostCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF003EC7),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.blue.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 10)),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set your approval mode', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
          SizedBox(height: 8),
          Text('Choose auto-accept or manual verification depending on the event.', style: TextStyle(color: Colors.white70, height: 1.4)),
          SizedBox(height: 12),
          Row(
            children: [
              _Pill(label: 'Auto Accept'),
              SizedBox(width: 8),
              _Pill(label: 'Manual Verify'),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  final String title;
  final String meta;
  final Color accent;
  const _SessionCard({required this.title, required this.meta, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.groups, color: accent),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text(meta, style: const TextStyle(color: Color(0xFF515F74))),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: accent),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}
