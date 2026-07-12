import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/login_dialog.dart';
import '../../state/app_state.dart';
import '../courts/court_book_page.dart';
import '../courts/court_review_page.dart';
import '../courts/court_image_viewer_page.dart';

class CourtDetailPage extends ConsumerStatefulWidget {
  final String courtId;
  const CourtDetailPage({super.key, required this.courtId});

  @override
  ConsumerState<CourtDetailPage> createState() => _CourtDetailPageState();
}

class _CourtDetailPageState extends ConsumerState<CourtDetailPage> {
  Map<String, dynamic>? _court;
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final client = ref.read(apiClientProvider);

    try {
      final results = await Future.wait([
        client.getCourt(widget.courtId, null),
        client.listCourtPosts(widget.courtId, null),
        client.listCourtReviews(widget.courtId),
      ]);
      final court = results[0] as Map<String, dynamic>;
      final posts = results[1] as List<Map<String, dynamic>>;
      final reviewsData = results[2] as Map<String, dynamic>;
      final reviewList = (reviewsData['reviews'] as List?)
              ?.whereType<Map>()
              .map((m) => m.map((k, v) => MapEntry(k.toString(), v)))
              .toList() ??
          <Map<String, dynamic>>[];
      if (mounted) {
        setState(() {
          _court = court;
          _posts = posts;
          _reviews = reviewList;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _court == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
              const SizedBox(height: 12),
              Text('Failed to load court', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              FilledButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final court = _court!;
    final images = (court['images'] as List?)?.whereType<Map>().toList() ?? [];
    final venue = court['venue'] as Map<String, dynamic>?;
    final venueName = venue?['name']?.toString() ?? '';
    final address = venue?['address']?.toString() ?? '';
    final sport = court['sport_type']?.toString() ?? '';
    final surface = court['surface_type']?.toString() ?? '';
    final level = court['skill_level']?.toString() ?? '';
    final price = court['price_per_hour'];
    final isOpen = court['status'] == 'open';
    final description = court['description']?.toString() ?? '';
    final openingHours = court['opening_hours'] as Map<String, dynamic>? ?? {};
    final auth = ref.watch(authProvider);
    final reviewsAsync = ref.watch(courtReviewsProvider(widget.courtId));
    final reviewsData = reviewsAsync.valueOrNull;
    final avgRating = reviewsData?['avg_rating'] as num? ?? 0;
    final reviewCount = reviewsData?['review_count'] as int? ?? 0;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 320,
            pinned: true,
            stretch: true,
            backgroundColor: Colors.white,
            leading: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.share, color: Colors.white, size: 20),
                  onPressed: () {},
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: images.isNotEmpty
                  ? GestureDetector(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => CourtImageViewerPage(
                              images: images.map((i) => i['url']?.toString() ?? '').toList(),
                              initialIndex: 0,
                            ),
                          ),
                        );
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CachedNetworkImage(
                            imageUrl: images[0]['url']?.toString() ?? '',
                            fit: BoxFit.cover,
                            placeholder: (_, __) => _CourtPlaceholder(sport: sport),
                            errorWidget: (_, __, ___) => _CourtPlaceholder(sport: sport),
                          ),
                          if (images.length > 1)
                            Positioned(
                              bottom: 12,
                              right: 12,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.photo_library, color: Colors.white, size: 14),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${images.length}',
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : _CourtPlaceholder(sport: sport),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(court['name']?.toString() ?? '',
                                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                            if (venueName.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(venueName,
                                  style: const TextStyle(fontSize: 15, color: Color(0xFF003EC7), fontWeight: FontWeight.w600)),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: isOpen ? const Color(0xFFEAF8F2) : const Color(0xFFFEF3CD),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isOpen ? 'Open' : 'Closed',
                          style: TextStyle(
                            color: isOpen ? const Color(0xFF005A3C) : const Color(0xFF856404),
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  if (address.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF737688)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(address, style: const TextStyle(color: Color(0xFF515F74), fontSize: 14)),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Stats
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F4F6),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatItem(icon: Icons.attach_money, value: price != null ? '\$${(price as num).toInt()}' : 'Free', label: 'per hr'),
                        _StatItem(icon: Icons.sports, value: sport, label: 'sport'),
                        _StatItem(icon: Icons.grid_view, value: surface, label: 'surface'),
                        _StatItem(icon: Icons.signal_cellular_alt, value: level, label: 'level'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Actions
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            if (!auth.isAuthenticated) {
                              showLoginRequiredDialog(context);
                              return;
                            }
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => CourtBookPage(courtId: widget.courtId, courtName: court['name']?.toString() ?? 'Court'),
                            ));
                          },
                          icon: const Icon(Icons.calendar_today, size: 18),
                          label: const Text('Book Now'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {},
                          icon: const Icon(Icons.directions, size: 18),
                          label: const Text('Directions'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Description
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('About', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(description, style: const TextStyle(color: Color(0xFF515F74), height: 1.5)),
                  ],

                  // ── Photo Album ──
                  if (images.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Text('Photos', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0xFFE3E8FF), borderRadius: BorderRadius.circular(999)),
                          child: Text('${images.length}', style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 120,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: images.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final url = images[index]['url']?.toString() ?? '';
                          return GestureDetector(
                            onTap: () {
                              Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => CourtImageViewerPage(
                                  images: images.map((i) => i['url']?.toString() ?? '').toList(),
                                  initialIndex: index,
                                ),
                              ));
                            },
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: CachedNetworkImage(
                                imageUrl: url,
                                width: 160,
                                height: 120,
                                fit: BoxFit.cover,
                                placeholder: (_, __) => Container(width: 160, height: 120, color: const Color(0xFFF2F4F6)),
                                errorWidget: (_, __, ___) => Container(
                                  width: 160,
                                  height: 120,
                                  color: const Color(0xFFF2F4F6),
                                  child: const Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  // ── Services ──
                  const SizedBox(height: 24),
                  Text('Services & Facilities', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ServiceChip(icon: Icons.sports, label: '$sport Court'),
                      _ServiceChip(icon: Icons.layers, label: '$surface Surface'),
                      if (court['phone'] != null) _ServiceChip(icon: Icons.phone, label: 'Phone Booking'),
                      if (openingHours.isNotEmpty) _ServiceChip(icon: Icons.access_time, label: 'Open Today'),
                      _ServiceChip(icon: Icons.signal_cellular_alt, label: '$level Level'),
                      _ServiceChip(icon: Icons.timer, label: '${court['booking_slot_minutes'] ?? 60} min slots'),
                    ],
                  ),

                  // ── Reviews ──
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text('Reviews', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const Spacer(),
                      if (reviewCount > 0)
                        TextButton(
                          onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CourtReviewPage(courtId: widget.courtId))),
                          child: const Text('See all'),
                        ),
                    ],
                  ),
                  if (reviewCount > 0) ...[
                    Row(
                      children: [
                        ...List.generate(5, (i) => Icon(
                              i < avgRating.round() ? Icons.star : Icons.star_border,
                              size: 20,
                              color: const Color(0xFFF59E0B),
                            )),
                        const SizedBox(width: 8),
                        Text('${avgRating.toStringAsFixed(1)} ($reviewCount reviews)',
                            style: const TextStyle(color: Color(0xFF515F74), fontWeight: FontWeight.w600)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ..._reviews.take(3).map((review) => _ReviewCard(review: review)),
                  ] else
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text('No reviews yet', style: TextStyle(color: Color(0xFF737688))),
                    ),

                  // ── Opening Hours ──
                  const SizedBox(height: 24),
                  Text('Opening Hours', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  _OpeningHoursTable(hours: openingHours),

                  // ── Posts ──
                  if (_posts.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text('Updates', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 12),
                    ..._posts.map((post) => _PostCard(
                          title: post['title']?.toString() ?? '',
                          body: post['body']?.toString() ?? '',
                          date: post['published_at']?.toString() ?? '',
                        )),
                  ],

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _ServiceChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E3E5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF003EC7)),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final rating = review['rating'] as num? ?? 0;
    final comment = review['comment']?.toString() ?? '';
    final userId = review['user_id']?.toString() ?? '';
    final createdAt = review['created_at']?.toString() ?? '';
    final initials = userId.isNotEmpty
        ? userId.replaceFirst('user_', '').toUpperCase()
        : '?';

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
                    Text(userId, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    if (createdAt.isNotEmpty)
                      Text(createdAt.split('T').first, style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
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
            Text(comment, style: const TextStyle(color: Color(0xFF515F74), height: 1.4, fontSize: 13)),
          ],
        ],
      ),
    );
  }
}

class _CourtPlaceholder extends StatelessWidget {
  final String sport;
  const _CourtPlaceholder({required this.sport});

  static const _sportGradients = {
    'Tennis': [Color(0xFF0052FF), Color(0xFF00C6FF)],
    'Basketball': [Color(0xFFFF6B00), Color(0xFFFF9800)],
    'Soccer': [Color(0xFF00A651), Color(0xFF7ED957)],
  };

  static const _sportIcons = {
    'Tennis': Icons.sports_tennis,
    'Basketball': Icons.sports_basketball,
    'Soccer': Icons.sports_soccer,
  };

  @override
  Widget build(BuildContext context) {
    final g = _sportGradients[sport] ?? _sportGradients['Tennis']!;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: g, begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Center(
        child: Icon(_sportIcons[sport] ?? Icons.sports_tennis, size: 80, color: Colors.white.withValues(alpha: 0.4)),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatItem({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: const Color(0xFF003EC7)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
        Text(label, style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
      ],
    );
  }
}

class _OpeningHoursTable extends StatelessWidget {
  final Map<String, dynamic> hours;
  const _OpeningHoursTable({required this.hours});

  static const _shortDays = {
    'mon': 'Mon', 'tue': 'Tue', 'wed': 'Wed',
    'thu': 'Thu', 'fri': 'Fri', 'sat': 'Sat', 'sun': 'Sun',
  };

  @override
  Widget build(BuildContext context) {
    if (hours.isEmpty) {
      return const Text('Hours not available', style: TextStyle(color: Color(0xFF737688)));
    }
    final todayKey = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'][(DateTime.now().weekday - 1) % 7];

    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF2F4F6), borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.all(12),
      child: Column(
        children: _shortDays.entries.map((entry) {
          final data = hours[entry.key];
          final isClosed = data == null || (data is Map && data['closed'] == true);
          final timeText = isClosed ? 'Closed' : '${data['open']} - ${data['close']}';
          final isToday = entry.key == todayKey;

          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(entry.value, style: TextStyle(
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 13,
                    color: isToday ? const Color(0xFF003EC7) : const Color(0xFF515F74),
                  )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(timeText, style: TextStyle(
                    color: isClosed ? const Color(0xFFCC3333) : isToday ? const Color(0xFF003EC7) : const Color(0xFF515F74),
                    fontWeight: isClosed || isToday ? FontWeight.w700 : FontWeight.normal,
                    fontSize: 13,
                  )),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final String title;
  final String body;
  final String date;
  const _PostCard({required this.title, required this.body, required this.date});

  @override
  Widget build(BuildContext context) {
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
          Row(children: [
            const Icon(Icons.campaign_outlined, size: 18, color: Color(0xFF003EC7)),
            const SizedBox(width: 8),
            Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(color: Color(0xFF515F74), height: 1.4)),
          if (date.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(date, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
