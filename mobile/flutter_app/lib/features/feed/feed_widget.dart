import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../host/host_page.dart';
import '../../shared/login_dialog.dart';
import '../../shared/notification_scheduler.dart';
import '../../state/app_state.dart';

class FeedWidget extends ConsumerWidget {
  final List<Map<String, String>> items;
  const FeedWidget({super.key, required this.items});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final sessions = ref.watch(sessionsProvider).valueOrNull ?? <Map<String, dynamic>>[];
    final mySessions = ref.watch(mySessionsProvider).valueOrNull ?? [];
    final joinedIds = mySessions.map((s) => s['id']?.toString() ?? '').toSet();
    final theme = Theme.of(context);

    final matches = sessions.map((s) {
      final id = s['id']?.toString() ?? '';
      final isJoined = joinedIds.contains(id);
      return {
        'id': id,
        'title': s['title']?.toString() ?? 'Open Match',
        'level': s['skill_level']?.toString() ?? 'All levels',
        'location': s['location'] is Map ? (s['location'] as Map)['name']?.toString() ?? '' : '',
        'time': _formatTime(s['starts_at']?.toString()),
        'slots': '${s['capacity']?.toString() ?? '?'} Slots',
        'cta': isJoined ? 'Joined' : 'Join Match',
        'isJoined': isJoined.toString(),
      };
    }).toList();
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: _HeroHeader(theme: theme, isAuthenticated: auth.isAuthenticated),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SearchBar(theme: theme),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            child: _SectionHeader(
              title: 'Open Matches Nearby',
              action: 'View Map',
              onAction: () {},
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              mainAxisExtent: 206,
              mainAxisSpacing: 12,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final match = matches[index];
                final sessionId = match['id'] ?? '';
                return _MatchCard(
                  match: match,
                  isAuthenticated: auth.isAuthenticated,
                  onJoin: () async {
                    final client = ref.read(apiClientProvider);
                    try {
                      await client.joinSession(sessionId, auth.accessToken!);
                      // Schedule local reminders for this session
                      final startsAt = match['starts_at']?.toString();
                      final title = match['title']?.toString() ?? 'Session';
                      if (startsAt != null) {
                        final dt = DateTime.tryParse(startsAt);
                        if (dt != null) {
                          await NotificationScheduler.scheduleSessionReminders(
                            sessionId: sessionId.toString(),
                            title: title,
                            startsAt: dt,
                          );
                        }
                      }
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Joined successfully!')),
                        );
                      }
                    } catch (e) {
                      final msg = e.toString();
                      // 409 = already joined — not a real error
                      if (msg.contains('409') || msg.contains('Already') || msg.contains('already')) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Already in this session')),
                          );
                        }
                      } else if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Failed to join session')),
                        );
                      }
                    }
                    ref.invalidate(mySessionsProvider);
                  },
                );
              },
              childCount: matches.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: _SectionTitle(text: 'Athlete Feed'),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final item = items[index % items.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: item['type'] == 'achievement'
                      ? _AchievementCard(
                          user: 'Sarah_Sprint',
                          time: '5 hours ago',
                          title: item['title'] ?? 'New Personal Best!',
                          subtitle: item['subtitle'] ?? 'Top 5% locally',
                          xpLabel: '+120 XP',
                        )
                      : _VideoPostCard(
                          user: 'Marcus_Dunks',
                          time: '2 hours ago',
                          title: item['title'] ?? 'Finally hit the reverse windmill.',
                          subtitle: item['subtitle'] ?? 'Urban Pro League',
                        ),
                );
              },
              childCount: items.length,
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _SectionHeader(
              title: 'Trending Clubs',
              action: '',
              onAction: () {},
              trailingIcon: Icons.trending_up,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _ClubTile(club: _clubs[index]),
              ),
              childCount: _clubs.length,
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverToBoxAdapter(
            child: _SkillGuideCard(),
          ),
        ),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  final ThemeData theme;
  final bool isAuthenticated;
  const _HeroHeader({required this.theme, required this.isAuthenticated});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discovery Hub',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: const Color(0xFF003EC7),
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Find your next challenge, join a squad, and track your local competitive scene.',
          style: theme.textTheme.titleMedium?.copyWith(
            color: const Color(0xFF515F74),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              if (!isAuthenticated) {
                showLoginRequiredDialog(context);
                return;
              }
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HostPage(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF003EC7),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.add_circle),
            label: const Text('Create Match'),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final ThemeData theme;
  const _SearchBar({required this.theme});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Color(0xFF737688)),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search by location, sport, or skill level...',
                hintStyle: theme.textTheme.bodyMedium?.copyWith(color: const Color(0xFF737688)),
                border: InputBorder.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String action;
  final VoidCallback onAction;
  final IconData? trailingIcon;

  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onAction,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 6),
              Icon(trailingIcon, size: 20, color: const Color(0xFF003EC7)),
            ],
          ],
        ),
        if (action.isNotEmpty)
          GestureDetector(
            onTap: onAction,
            child: Text(
              action,
              style: const TextStyle(
                color: Color(0xFF003EC7),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final Map<String, String> match;
  final bool isAuthenticated;
  final VoidCallback? onJoin;

  const _MatchCard({required this.match, required this.isAuthenticated, this.onJoin});

  @override
  Widget build(BuildContext context) {
    final isPro = match['level'] == 'Pro';
    final isJoined = match['isJoined'] == 'true';
    final accent = isPro ? const Color(0xFF0052FF) : const Color(0xFF007550);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: isJoined ? const Color(0xFF005A3C).withValues(alpha: 0.3) : const Color(0xFFC3C5D9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _Pill(
                label: match['level'] ?? 'Intermediate',
                foreground: isPro ? const Color(0xFF003EC7) : const Color(0xFF005A3C),
                background: isPro ? const Color(0xFFDDE1FF) : const Color(0xFFD5E3FD),
              ),
              if (isJoined)
                const _Pill(
                  label: 'Joined',
                  foreground: Color(0xFF005A3C),
                  background: Color(0xFFD5F5E8),
                )
              else
                Text(
                  match['slots'] ?? '4/6 Slots',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF515F74),
                        fontWeight: FontWeight.w600,
                      ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            match['title'] ?? '',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 6),
          _MetaRow(icon: Icons.location_on, text: match['location'] ?? ''),
          const SizedBox(height: 2),
          _MetaRow(icon: Icons.schedule, text: match['time'] ?? ''),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: isJoined
                ? OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF005A3C),
                      side: const BorderSide(color: Color(0xFF005A3C)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: null,
                    child: const Text('Joined'),
                  )
                : FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: accent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    onPressed: () {
                      if (!isAuthenticated) {
                        showLoginRequiredDialog(context);
                        return;
                      }
                      onJoin?.call();
                    },
                    child: Text(match['cta'] ?? 'Join Match'),
                  ),
          ),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MetaRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF737688)),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(color: Color(0xFF515F74), fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  final Color foreground;
  final Color background;

  const _Pill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: foreground,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Achievement, video post, club tile, and skill guide cards (read-only)

class _AchievementCard extends StatelessWidget {
  final String user;
  final String time;
  final String title;
  final String subtitle;
  final String xpLabel;
  const _AchievementCard({
    required this.user,
    required this.time,
    required this.title,
    required this.subtitle,
    required this.xpLabel,
  });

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
              const CircleAvatar(
                radius: 16,
                backgroundColor: Color(0xFF003EC7),
                child: Icon(Icons.person, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 8),
              Text(
                user,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                time,
                style: const TextStyle(color: Color(0xFF737688), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(color: Color(0xFF515F74), height: 1.35),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Icon(Icons.emoji_events, size: 16, color: Color(0xFF005A3C)),
              const SizedBox(width: 4),
              Text(
                xpLabel,
                style: const TextStyle(
                  color: Color(0xFF005A3C),
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VideoPostCard extends StatelessWidget {
  final String user;
  final String time;
  final String title;
  final String subtitle;
  const _VideoPostCard({
    required this.user,
    required this.time,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: Color(0xFF0D1C2F),
                  child: Icon(Icons.person, size: 18, color: Colors.white),
                ),
                const SizedBox(width: 8),
                Text(user, style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(time, style: const TextStyle(color: Color(0xFF737688), fontSize: 12)),
              ],
            ),
          ),
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D1C2F), Color(0xFF1A2E4A)],
              ),
            ),
            child: const Center(
              child: Icon(Icons.play_circle_fill, size: 52, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF515F74), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClubTile extends StatelessWidget {
  final Map<String, String> club;
  const _ClubTile({required this.club});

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
              color: const Color(0xFF003EC7).withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.groups, color: Color(0xFF003EC7)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  club['name'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  club['info'] ?? '',
                  style: const TextStyle(color: Color(0xFF515F74)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
        ],
      ),
    );
  }
}

class _SkillGuideCard extends StatelessWidget {
  const _SkillGuideCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E3E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Skill Level Guide',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 12),
          const _GuideRow(label: 'Beginner', desc: 'New to the sport, learning basics'),
          const SizedBox(height: 8),
          const _GuideRow(label: 'Intermediate', desc: 'Consistent play, knows rules and strategy'),
          const SizedBox(height: 8),
          const _GuideRow(label: 'Advanced', desc: 'Competitive, tournament experience'),
        ],
      ),
    );
  }
}

class _GuideRow extends StatelessWidget {
  final String label;
  final String desc;
  const _GuideRow({required this.label, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFF003EC7),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            desc,
            style: const TextStyle(color: Color(0xFF515F74)),
          ),
        ),
      ],
    );
  }
}

String _formatTime(String? iso) {
  if (iso == null || iso.isEmpty) return '';
  try {
    final dt = DateTime.parse(iso);
    final now = DateTime.now();
    final diff = dt.difference(now);
    if (diff.isNegative) return dt.toLocal().toString().substring(11, 16);
    if (diff.inDays == 0) return 'Today ${dt.toLocal().toString().substring(11, 16)}';
    if (diff.inDays == 1) return 'Tomorrow ${dt.toLocal().toString().substring(11, 16)}';
    final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${weekdays[dt.weekday - 1]} ${dt.toLocal().toString().substring(11, 16)}';
  } catch (_) {
    return iso;
  }
}

final List<Map<String, String>> _clubs = const [];
