import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat/chat_page.dart';
import '../classes/class_page.dart';
import '../courts/court_page.dart';
import '../reviews/review_page.dart';
import '../sessions/session_page.dart';
import '../workspaces/workspace_page.dart';
import '../../state/app_state.dart';

class ProfilePage extends ConsumerWidget {
  final Map<String, dynamic>? profile;
  final List<Map<String, String>> metrics;

  const ProfilePage({
    super.key,
    this.profile,
    this.metrics = const [
      {'label': 'Rank', 'value': '#12'},
      {'label': 'XP', 'value': '14.2k'},
      {'label': 'Wins', 'value': '68'},
    ],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final summaryMetrics = ref.watch(dashboardSummaryProvider).valueOrNull?.metrics ?? const [];
    final resolvedProfile = profile ?? auth.profile ?? const <String, dynamic>{};
    final resolvedMetrics = metrics.isNotEmpty
        ? metrics
        : summaryMetrics.isNotEmpty
            ? summaryMetrics
            : const [
                {'label': 'Rank', 'value': '#12'},
                {'label': 'XP', 'value': '14.2k'},
                {'label': 'Wins', 'value': '68'},
              ];
    final displayName = resolvedProfile['display_name']?.toString() ?? 'Khoa Sports';
    final bio = resolvedProfile['bio']?.toString() ?? 'Coach, player, and session host';
    final avatar = (displayName.isNotEmpty ? displayName : 'KS')
        .split(' ')
        .map((part) => part.isNotEmpty ? part[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _ProfileHeader(displayName: displayName, bio: bio, avatar: avatar),
        const SizedBox(height: 16),
        _StatsRow(metrics: resolvedMetrics),
        const SizedBox(height: 16),
        const _Section(
          title: 'Basic Info',
          body: 'Name, phone number, location, and sports preferences live here.',
        ),
        const SizedBox(height: 12),
        const _MissionCard(),
        const SizedBox(height: 12),
        const _MediaCard(),
        const SizedBox(height: 12),
        _ShortcutPanel(
          shortcuts: [
            _ShortcutData(
              title: 'Sessions',
              subtitle: 'Hosted matches and clubs',
              icon: Icons.sports_soccer,
              color: const Color(0xFF003EC7),
              builder: (_) => const SessionPage(),
            ),
            _ShortcutData(
              title: 'Courts',
              subtitle: 'Nearby venues and slots',
              icon: Icons.sports_tennis,
              color: const Color(0xFF005A3C),
              builder: (_) => const CourtPage(),
            ),
            _ShortcutData(
              title: 'Workspaces',
              subtitle: 'Coach and venue tools',
              icon: Icons.workspaces,
              color: const Color(0xFF0D1C2F),
              builder: (_) => const WorkspacePage(),
            ),
            _ShortcutData(
              title: 'Classes',
              subtitle: 'Coach training blocks',
              icon: Icons.school,
              color: const Color(0xFF003EC7),
              builder: (_) => const ClassPage(),
            ),
            _ShortcutData(
              title: 'Chat',
              subtitle: 'Group conversations',
              icon: Icons.chat_bubble_outline,
              color: const Color(0xFF0052FF),
              builder: (_) => const ChatPage(),
            ),
            _ShortcutData(
              title: 'Reviews',
              subtitle: 'Feedback and ratings',
              icon: Icons.rate_review,
              color: const Color(0xFF005A3C),
              builder: (_) => const ReviewPage(),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String displayName;
  final String bio;
  final String avatar;

  const _ProfileHeader({
    required this.displayName,
    required this.bio,
    required this.avatar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF003EC7),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: Colors.white,
            child: Text(
              avatar.isEmpty ? 'KS' : avatar,
              style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  bio,
                  style: const TextStyle(color: Colors.white70, height: 1.35),
                ),
                const SizedBox(height: 12),
                const Row(
                  children: [
                    _ProfilePill(label: '84 Matches'),
                    SizedBox(width: 8),
                    _ProfilePill(label: '27 Missions'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final List<Map<String, String>> metrics;
  const _StatsRow({required this.metrics});

  @override
  Widget build(BuildContext context) {
    final items = metrics.isNotEmpty
        ? metrics
        : const [
            {'label': 'Rank', 'value': '#12'},
            {'label': 'XP', 'value': '14.2k'},
            {'label': 'Wins', 'value': '68'},
          ];
    return Row(
      children: [
        Expanded(child: _StatTile(label: items[0]['label'] ?? 'Rank', value: items[0]['value'] ?? '#12')),
        const SizedBox(width: 12),
        Expanded(child: _StatTile(label: items.length > 1 ? items[1]['label'] ?? 'XP' : 'XP', value: items.length > 1 ? items[1]['value'] ?? '14.2k' : '14.2k')),
        const SizedBox(width: 12),
        Expanded(child: _StatTile(label: items.length > 2 ? items[2]['label'] ?? 'Wins' : 'Wins', value: items.length > 2 ? items[2]['value'] ?? '68' : '68')),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFF003EC7),
            ),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF515F74), fontSize: 12)),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(body),
          ],
        ),
      ),
    );
  }
}

class _MissionCard extends StatelessWidget {
  const _MissionCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Color(0xFF005A3C)),
              const SizedBox(width: 8),
              Text(
                'Daily Missions',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _MissionRow(
            title: 'Complete 10K steps',
            subtitle: '80% complete · +120 XP reward',
            progress: 0.8,
          ),
          const SizedBox(height: 12),
          const _MissionRow(
            title: 'Post one highlight video',
            subtitle: 'Unlocked today · +90 XP reward',
            progress: 1.0,
          ),
        ],
      ),
    );
  }
}

class _MissionRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final double progress;
  const _MissionRow({required this.title, required this.subtitle, required this.progress});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(color: Color(0xFF515F74), height: 1.35)),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              minHeight: 8,
              value: progress,
              backgroundColor: const Color(0xFFE3E8FF),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF003EC7)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Media Timeline',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          const _MediaTile(
            title: 'Brooklyn 3v3 Highlights',
            subtitle: 'Video · Shared to session feed',
            icon: Icons.play_circle_fill,
          ),
          const SizedBox(height: 10),
          const _MediaTile(
            title: 'Training Session Album',
            subtitle: 'Images · 8 photos · 1 album',
            icon: Icons.photo_library,
          ),
        ],
      ),
    );
  }
}

class _ShortcutPanel extends StatelessWidget {
  final List<_ShortcutData> shortcuts;

  const _ShortcutPanel({required this.shortcuts});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Quick Access',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: shortcuts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 92,
            ),
            itemBuilder: (context, index) {
              final shortcut = shortcuts[index];
              return _ShortcutTile(shortcut: shortcut);
            },
          ),
        ],
      ),
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final _ShortcutData shortcut;
  const _ShortcutTile({required this.shortcut});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: shortcut.builder,
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFF7F9FB),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E9F2)),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: shortcut.color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(shortcut.icon, color: shortcut.color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(shortcut.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(
                    shortcut.subtitle,
                    style: const TextStyle(color: Color(0xFF515F74), fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShortcutData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;

  const _ShortcutData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.builder,
  });
}

class _MediaTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  const _MediaTile({required this.title, required this.subtitle, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F2)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE3E8FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF003EC7)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Text(subtitle, style: const TextStyle(color: Color(0xFF515F74))),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
        ],
      ),
    );
  }
}

class _ProfilePill extends StatelessWidget {
  final String label;
  const _ProfilePill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white24),
      ),
      child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
