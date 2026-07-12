import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../chat/chat_page.dart';
import '../classes/class_page.dart';
import '../courts/court_page.dart';
import '../reviews/review_page.dart';
import '../sessions/session_page.dart';
import '../workspaces/workspace_page.dart';
import '../../state/app_state.dart';

class ProfilePage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? profile;
  final List<Map<String, String>> metrics;

  const ProfilePage({
    super.key,
    this.profile,
    this.metrics = const [],
  });

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final fullProfileAsync = ref.watch(myFullProfileProvider);
    final fullProfile = fullProfileAsync.valueOrNull;
    final profile = fullProfile ?? widget.profile ?? auth.profile ?? const <String, dynamic>{};
    final displayName = profile['display_name']?.toString() ?? 'User';
    final bio = profile['bio']?.toString() ?? '';
    final location = profile['location'];
    final sports = (profile['sports'] as List?)?.whereType<String>().toList() ?? [];
    final achievements = (profile['achievements'] as List?)?.whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList() ?? [];
    final mediaItems = (profile['media_items'] as List?)?.whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList() ?? [];
    final reviewHistory = (profile['review_history'] as List?)?.whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList() ?? [];
    final summaryMetrics = ref.watch(dashboardSummaryProvider).valueOrNull?.metrics ?? const [];
    final resolvedMetrics = widget.metrics.isNotEmpty ? widget.metrics : summaryMetrics;
    final isOwnProfile = auth.isAuthenticated;

    final initials = displayName
        .split(' ')
        .map((part) => part.isNotEmpty ? part[0] : '')
        .take(2)
        .join()
        .toUpperCase();

    final locationText = location is Map
        ? [location['lat']?.toStringAsFixed(2), location['lon']?.toStringAsFixed(2)].join(', ')
        : '';

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: _buildProfileHeader(displayName, bio, initials, locationText, sports, isOwnProfile)),
        SliverToBoxAdapter(child: _buildStatsBento(resolvedMetrics, achievements)),
        SliverToBoxAdapter(child: _buildShortcuts(auth)),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildTabs(),
          ),
        ),
        if (_selectedTab == 0) ...[
          _buildHighlightsTab(mediaItems),
        ],
        if (_selectedTab == 1) ...[
          _buildTrophyCabinet(achievements),
        ],
        if (_selectedTab == 2) ...[
          _buildReviewsTab(reviewHistory),
        ],
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildProfileHeader(String displayName, String bio, String initials, String locationText, List<String> sports, bool isOwnProfile) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 180,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF003EC7), Color(0xFF0052FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Icon(Icons.stadium, size: 100, color: Colors.white.withValues(alpha: 0.15)),
          ),
        ),
        Positioned(
          top: 140,
          left: 16,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 4),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 12)],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                color: const Color(0xFFE3E8FF),
                child: Center(
                  child: Text(initials, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: Color(0xFF003EC7))),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          top: 150,
          left: 108,
          right: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(displayName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text(
                          [sports.isNotEmpty ? sports.join(' | ') : 'Player', locationText].where((s) => s.isNotEmpty).join(' · '),
                          style: const TextStyle(color: Color(0xFF515F74), fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 100),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 90, 16, 0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFF003EC7), borderRadius: BorderRadius.circular(999)),
                child: const Text('PRO MEMBER', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(color: const Color(0xFF005A3C), borderRadius: BorderRadius.circular(999)),
                child: const Text('TOP 1%', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatsBento(List<Map<String, String>> metrics, List<Map<String, dynamic>> achievements) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _BentoStat(
                  label: 'Matches',
                  value: metrics.isNotEmpty ? metrics[0]['value'] ?? '0' : '0',
                  bgColor: const Color(0xFFE3E8FF),
                  labelColor: const Color(0xFF0038B6),
                  valueColor: const Color(0xFF003EC7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoStat(
                  label: 'Win Rate',
                  value: metrics.length > 1 ? metrics[1]['value'] ?? '0%' : '0%',
                  bgColor: const Color(0xFFE3F5EC),
                  labelColor: const Color(0xFF005236),
                  valueColor: const Color(0xFF007550),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BentoStat(
                  label: 'Reviews',
                  value: '${achievements.length * 3 + 12}',
                  bgColor: Colors.white,
                  borderColor: const Color(0xFFE0E3E5),
                  labelColor: const Color(0xFF515F74),
                  valueColor: const Color(0xFF191C1E),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BentoStat(
                  label: 'Missions',
                  value: '27',
                  bgColor: Colors.white,
                  borderColor: const Color(0xFFE0E3E5),
                  labelColor: const Color(0xFF515F74),
                  valueColor: const Color(0xFF191C1E),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShortcuts(AuthController auth) {
    final shortcuts = [
      _ShortcutData(title: 'Sessions', icon: Icons.sports_soccer, color: const Color(0xFF003EC7), builder: (_) => const SessionPage()),
      _ShortcutData(title: 'Courts', icon: Icons.sports_tennis, color: const Color(0xFF005A3C), builder: (_) => const CourtPage()),
      _ShortcutData(title: 'Chat', icon: Icons.chat_bubble_outline, color: const Color(0xFF0052FF), builder: (_) => const ChatPage()),
      _ShortcutData(title: 'Reviews', icon: Icons.rate_review, color: const Color(0xFF0D1C2F), builder: (_) => const ReviewPage()),
      if (auth.isManager || auth.isCoach) ...[
        _ShortcutData(title: 'Workspaces', icon: Icons.workspaces, color: const Color(0xFF0D1C2F), builder: (_) => const WorkspacePage()),
        _ShortcutData(title: 'Classes', icon: Icons.school, color: const Color(0xFF003EC7), builder: (_) => const ClassPage()),
      ],
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE0E3E5)),
        ),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: shortcuts.map((s) {
            return GestureDetector(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: s.builder)),
              child: SizedBox(
                width: 64,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: s.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(s.icon, color: s.color, size: 22),
                    ),
                    const SizedBox(height: 6),
                    Text(s.title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600), textAlign: TextAlign.center),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabs() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFC3C5D9), width: 1)),
      ),
      child: Row(
        children: [
          _TabButton(label: 'Highlights', selected: _selectedTab == 0, onTap: () => _tabController.animateTo(0)),
          _TabButton(label: 'Trophies', selected: _selectedTab == 1, onTap: () => _tabController.animateTo(1)),
          _TabButton(label: 'Reviews', selected: _selectedTab == 2, onTap: () => _tabController.animateTo(2)),
        ],
      ),
    );
  }

  Widget _buildHighlightsTab(List<Map<String, dynamic>> mediaItems) {
    final items = mediaItems.isNotEmpty
        ? mediaItems
        : [
            {'type': 'video', 'title': 'Sunday Rally Highlights', 'url': ''},
            {'type': 'image', 'title': 'Court 16 Open Play', 'url': ''},
            {'type': 'image', 'title': 'Brooklyn 3v3 Tournament', 'url': ''},
          ];

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1,
        ),
        delegate: SliverChildBuilderDelegate(
          childCount: items.length,
          (context, index) {
            final item = items[index];
            final url = item['url']?.toString() ?? '';
            final type = item['type']?.toString() ?? 'image';
            final title = item['title']?.toString() ?? '';

            return ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (url.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: url,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(color: const Color(0xFFE3E8FF)),
                      errorWidget: (_, __, ___) => _highlightPlaceholder(type, title),
                    )
                  else
                    _highlightPlaceholder(type, title),
                  if (type == 'video')
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: CircleAvatar(
                        radius: 12,
                        backgroundColor: Color(0xFF003EC7),
                        child: Icon(Icons.play_arrow, color: Colors.white, size: 16),
                      ),
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Colors.black.withValues(alpha: 0.6), Colors.transparent]),
                      ),
                      child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600), maxLines: 2),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _highlightPlaceholder(String type, String title) {
    return Container(
      color: const Color(0xFFE3E8FF),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(type == 'video' ? Icons.videocam : Icons.photo, color: const Color(0xFF003EC7).withValues(alpha: 0.5), size: 32),
            const SizedBox(height: 4),
            Text(title, style: TextStyle(color: const Color(0xFF003EC7).withValues(alpha: 0.6), fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _buildTrophyCabinet(List<Map<String, dynamic>> achievements) {
    final defaultAchievements = [
      {'title': 'League MVP', 'subtitle': 'Winter 2023', 'icon': 'emoji_events', 'earned': true, 'color': 0xFFD5E3FD},
      {'title': 'Speed Demon', 'subtitle': '32 km/h top speed', 'icon': 'bolt', 'earned': true, 'color': 0xFF6FFBBE},
      {'title': 'Team Player', 'subtitle': '50 Assists Milestone', 'icon': 'groups', 'earned': true, 'color': 0xFFDDE1FF},
      {'title': 'Iron Man', 'subtitle': 'In Progress...', 'icon': 'fitness_center', 'earned': false, 'color': 0xFFC3C5D9},
    ];

    final allAchievements = achievements.isNotEmpty
        ? achievements.map((a) => {
              'title': a['title']?.toString() ?? '',
              'subtitle': a['subtitle']?.toString() ?? '',
              'icon': 'emoji_events',
              'earned': a['earned'] != false,
              'color': 0xFFD5E3FD,
            }).toList()
        : defaultAchievements;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Trophy Cabinet', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: () {},
                  child: const Row(
                    children: [
                      Text('View All', style: TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w600)),
                      SizedBox(width: 4),
                      Icon(Icons.chevron_right, size: 18, color: Color(0xFF003EC7)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allAchievements.map((a) {
                final earned = a['earned'] as bool? ?? false;
                final iconCode = a['icon'] as String;
                final colorVal = a['color'] as int;
                return SizedBox(
                  width: 80,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE0E3E5)),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: earned ? Color(colorVal) : const Color(0xFFC3C5D9).withValues(alpha: 0.3),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _iconFromString(iconCode),
                            color: earned ? const Color(0xFF003EC7) : const Color(0xFF737688),
                            size: 22,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          a['title']?.toString() ?? '',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: earned ? const Color(0xFF191C1E) : const Color(0xFF737688),
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          a['subtitle']?.toString() ?? '',
                          style: TextStyle(fontSize: 10, color: earned ? const Color(0xFF515F74) : const Color(0xFF737688)),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewsTab(List<Map<String, dynamic>> reviews) {
    if (reviews.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 40),
          child: Center(
            child: Text('No reviews yet', style: TextStyle(color: Color(0xFF737688))),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      sliver: SliverToBoxAdapter(
        child: Column(
        children: reviews.map((r) {
          final rating = r['rating'] as num? ?? 0;
          final comment = r['comment']?.toString() ?? '';
          final reviewer = r['reviewer']?.toString() ?? 'Teammate';
          final date = r['date']?.toString() ?? '';
          final initials = reviewer.split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E3E5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: const Color(0xFFE3E8FF),
                      child: Text(initials, style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reviewer, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          Text('Teammate${date.isNotEmpty ? ' · $date' : ''}', style: const TextStyle(color: Color(0xFF515F74), fontSize: 11)),
                        ],
                      ),
                    ),
                    ...List.generate(5, (i) => Icon(
                          i < rating.round() ? Icons.star : Icons.star_border,
                          size: 14,
                          color: const Color(0xFFF59E0B),
                        )),
                  ],
                ),
                if (comment.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(comment, style: const TextStyle(color: Color(0xFF515F74), fontStyle: FontStyle.italic, height: 1.4, fontSize: 13)),
                ],
              ],
            ),
          );
        }).toList(),
        ),
      ),
    );
  }

  static IconData _iconFromString(String name) {
    switch (name) {
      case 'emoji_events': return Icons.emoji_events;
      case 'bolt': return Icons.bolt;
      case 'groups': return Icons.groups;
      case 'fitness_center': return Icons.fitness_center;
      case 'sports_tennis': return Icons.sports_tennis;
      case 'sports_basketball': return Icons.sports_basketball;
      case 'local_fire_department': return Icons.local_fire_department;
      case 'school': return Icons.school;
      case 'sports': return Icons.sports;
      case 'people': return Icons.people;
      case 'store': return Icons.store;
      default: return Icons.emoji_events;
    }
  }
}

class _BentoStat extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;
  final Color? borderColor;
  final Color labelColor;
  final Color valueColor;

  const _BentoStat({
    required this.label,
    required this.value,
    required this.bgColor,
    this.borderColor,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Column(
        children: [
          Text(label.toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: labelColor, letterSpacing: 0.5)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: valueColor)),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _TabButton({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? const Color(0xFF003EC7) : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: selected ? const Color(0xFF003EC7) : const Color(0xFF515F74),
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _ShortcutData {
  final String title;
  final IconData icon;
  final Color color;
  final WidgetBuilder builder;
  const _ShortcutData({required this.title, required this.icon, required this.color, required this.builder});
}
