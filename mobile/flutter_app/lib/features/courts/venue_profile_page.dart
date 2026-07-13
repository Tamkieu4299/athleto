import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../courts/court_detail_page.dart';
import '../courts/court_image_viewer_page.dart';
import '../manager/court_editor_page.dart';
import '../manager/venue_editor_page.dart';

class VenueProfilePage extends ConsumerStatefulWidget {
  final String venueId;
  const VenueProfilePage({super.key, required this.venueId});

  @override
  ConsumerState<VenueProfilePage> createState() => _VenueProfilePageState();
}

class _VenueProfilePageState extends ConsumerState<VenueProfilePage> {
  Map<String, dynamic>? _venue;
  List<Map<String, dynamic>> _courts = [];
  List<Map<String, dynamic>> _reviews = [];
  double _avgRating = 0;
  int _reviewCount = 0;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final client = ref.read(apiClientProvider);
    final auth = ref.read(authProvider);
    try {
      final results = await Future.wait([
        client.getVenue(widget.venueId, auth.accessToken),
        client.loadCourts(auth.accessToken),
      ]);
      final venue = results[0] as Map<String, dynamic>;
      final allCourts = results[1] as List<Map<String, dynamic>>;
      final venueCourts = allCourts.where((c) => c['venue_id']?.toString() == widget.venueId).toList();

      // Fetch reviews for all courts under this venue
      final allReviews = <Map<String, dynamic>>[];
      double totalRating = 0;
      int totalReviews = 0;
      for (final court in venueCourts) {
        try {
          final reviewData = await client.listCourtReviews(court['id'] as String);
          final reviews = (reviewData['reviews'] as List?)?.whereType<Map>().toList() ?? [];
          final avg = (reviewData['avg_rating'] as num?)?.toDouble() ?? 0;
          final count = (reviewData['review_count'] as int?) ?? 0;
          for (final r in reviews) {
            allReviews.add({...r, 'court_name': court['name']?.toString() ?? 'Court'});
          }
          totalRating += avg * count;
          totalReviews += count;
        } catch (_) {}
      }
      allReviews.sort((a, b) => (b['created_at'] ?? '').toString().compareTo((a['created_at'] ?? '').toString()));

      if (mounted) {
        setState(() {
          _venue = venue;
          _courts = venueCourts;
          _reviews = allReviews;
          _avgRating = totalReviews > 0 ? totalRating / totalReviews : 0;
          _reviewCount = totalReviews;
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
    if (_error != null || _venue == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
              const SizedBox(height: 12),
              Text('Failed to load venue', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              FilledButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final venue = _venue!;
    final images = (venue['images'] as List?)?.whereType<Map>().toList() ?? [];
    final name = venue['name']?.toString() ?? '';
    final address = venue['address']?.toString() ?? '';
    final description = venue['description']?.toString() ?? '';
    final phone = venue['contact_phone']?.toString() ?? '';
    final website = venue['website']?.toString() ?? '';
    final status = venue['status']?.toString() ?? 'active';
    final auth = ref.watch(authProvider);
    final isManager = auth.isManager;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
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
              if (isManager)
                Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => VenueEditorPage(venue: venue)),
                    ),
                  ),
                ),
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
                            placeholder: (_, __) => _VenuePlaceholder(name: name),
                            errorWidget: (_, __, ___) => _VenuePlaceholder(name: name),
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
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [Colors.transparent, Colors.black.withValues(alpha: 0.7)],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : _VenuePlaceholder(name: name),
            ),
          ),

          // Venue info
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0D1C2F),
                              ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: status == 'active' ? const Color(0xFFEAF8F2) : const Color(0xFFFEF3CD),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: status == 'active' ? const Color(0xFF005A3C) : const Color(0xFF856404),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFF515F74)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(address, style: const TextStyle(color: Color(0xFF515F74))),
                      ),
                    ],
                  ),
                  if (phone.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 16, color: Color(0xFF515F74)),
                        const SizedBox(width: 6),
                        Text(phone, style: const TextStyle(color: Color(0xFF515F74))),
                      ],
                    ),
                  ],
                  if (website.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.language, size: 16, color: Color(0xFF515F74)),
                        const SizedBox(width: 6),
                        Text(website, style: const TextStyle(color: Color(0xFF003EC7))),
                      ],
                    ),
                  ],
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Text(description, style: const TextStyle(color: Color(0xFF374151), height: 1.5)),
                  ],
                ],
              ),
            ),
          ),

          // Stats bar
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F4F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _VenueStat(value: '${_courts.length}', label: 'Courts'),
                  Container(width: 1, height: 32, color: const Color(0xFFE0E3E5)),
                  _VenueStat(
                    value: '${_courts.where((c) => c['status']?.toString() == 'open').length}',
                    label: 'Open',
                  ),
                  Container(width: 1, height: 32, color: const Color(0xFFE0E3E5)),
                  _VenueStat(
                    value: _courts.isNotEmpty
                        ? '\$${_courts.map((c) => c['price_per_hour'] ?? 0).reduce((a, b) => a > b ? a : b)}'
                        : '-',
                    label: 'Max/hr',
                  ),
                ],
              ),
            ),
          ),

          // Courts section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: Row(
                children: [
                  Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF003EC7), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 10),
                  Text(
                    'Courts',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  if (isManager)
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => CourtEditorPage(venueId: widget.venueId)),
                      ),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Add'),
                    ),
                ],
              ),
            ),
          ),

          if (_courts.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 32, horizontal: 20),
                child: Center(
                  child: Text('No courts yet', style: TextStyle(color: Color(0xFF737688))),
                ),
              ),
            ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.85,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _CourtCard(
                  court: _courts[index],
                  isManager: isManager,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CourtDetailPage(courtId: _courts[index]['id'] as String)),
                  ),
                  onEdit: isManager
                      ? () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => CourtEditorPage(venueId: widget.venueId, court: _courts[index]),
                            ),
                          )
                      : null,
                ),
                childCount: _courts.length,
              ),
            ),
          ),

          // Photo album strip
          if (images.length > 1) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
                child: Row(
                  children: [
                    Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF003EC7), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 10),
                    Text(
                      'Photos',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${images.length}',
                      style: const TextStyle(color: Color(0xFF737688), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: images.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final url = images[index]['url']?.toString() ?? '';
                    return GestureDetector(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => CourtImageViewerPage(
                            images: images.map((i) => i['url']?.toString() ?? '').toList(),
                            initialIndex: index,
                          ),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CachedNetworkImage(
                          imageUrl: url,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          placeholder: (_, __) => Container(
                            width: 120,
                            height: 120,
                            color: const Color(0xFFF2F4F6),
                            child: const Icon(Icons.image, color: Color(0xFFB0B8C9)),
                          ),
                          errorWidget: (_, __, ___) => Container(
                            width: 120,
                            height: 120,
                            color: const Color(0xFFF2F4F6),
                            child: const Icon(Icons.broken_image, color: Color(0xFFB0B8C9)),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // Reviews section
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
              child: Row(
                children: [
                  Container(width: 4, height: 20, decoration: BoxDecoration(color: const Color(0xFF003EC7), borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 10),
                  Text(
                    'Reviews',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  if (_reviewCount > 0) ...[
                    const SizedBox(width: 8),
                    Icon(Icons.star, size: 18, color: Colors.amber[700]),
                    const SizedBox(width: 4),
                    Text(
                      '${_avgRating.toStringAsFixed(1)} ($_reviewCount)',
                      style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600),
                    ),
                  ],
                ],
              ),
            ),
          ),

          if (_reviews.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 24, horizontal: 20),
                child: Center(
                  child: Text('No reviews yet', style: TextStyle(color: Color(0xFF737688))),
                ),
              ),
            ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _ReviewCard(review: _reviews[index]),
                ),
                childCount: _reviews.length,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }
}

class _VenuePlaceholder extends StatelessWidget {
  final String name;
  const _VenuePlaceholder({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF003EC7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.storefront, size: 64, color: Colors.white24),
            const SizedBox(height: 12),
            Text(
              name,
              style: const TextStyle(color: Colors.white70, fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _VenueStat extends StatelessWidget {
  final String value;
  final String label;
  const _VenueStat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF003EC7))),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Color(0xFF515F74), fontSize: 13)),
      ],
    );
  }
}

class _CourtCard extends StatelessWidget {
  final Map<String, dynamic> court;
  final bool isManager;
  final VoidCallback onTap;
  final VoidCallback? onEdit;

  const _CourtCard({
    required this.court,
    required this.isManager,
    required this.onTap,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final name = court['name']?.toString() ?? 'Court';
    final sport = court['sport_type']?.toString() ?? '';
    final surface = court['surface_type']?.toString() ?? '';
    final price = court['price_per_hour'];
    final isOpen = court['status']?.toString() == 'open';
    final images = (court['images'] as List?)?.whereType<Map>().toList() ?? [];
    final imageUrl = images.isNotEmpty ? images[0]['url']?.toString() : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE0E3E5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Court image or placeholder
            Expanded(
              flex: 3,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3E8FF),
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                    ),
                    child: imageUrl != null
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Center(
                                child: Icon(_sportIcon(sport), size: 32, color: const Color(0xFF003EC7).withValues(alpha: 0.4)),
                              ),
                              errorWidget: (_, __, ___) => Center(
                                child: Icon(_sportIcon(sport), size: 32, color: const Color(0xFF003EC7).withValues(alpha: 0.4)),
                              ),
                            ),
                          )
                        : Center(
                            child: Icon(_sportIcon(sport), size: 32, color: const Color(0xFF003EC7).withValues(alpha: 0.4)),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOpen ? const Color(0xFFEAF8F2) : const Color(0xFFFEF3CD),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        isOpen ? 'Open' : 'Closed',
                        style: TextStyle(
                          color: isOpen ? const Color(0xFF005A3C) : const Color(0xFF856404),
                          fontWeight: FontWeight.w700,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                  if (isManager && onEdit != null)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: onEdit,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit, size: 14, color: Color(0xFF003EC7)),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Court info
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '$sport · $surface',
                      style: const TextStyle(color: Color(0xFF515F74), fontSize: 11),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (price != null)
                      Text(
                        '\$$price/hr',
                        style: const TextStyle(
                          color: Color(0xFF003EC7),
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _sportIcon(String sport) {
    switch (sport.toLowerCase()) {
      case 'soccer':
      case 'football':
        return Icons.sports_soccer;
      case 'tennis':
        return Icons.sports_tennis;
      case 'basketball':
        return Icons.sports_basketball;
      case 'badminton':
        return Icons.sports_handball;
      case 'volleyball':
        return Icons.sports_volleyball;
      case 'swimming':
        return Icons.pool;
      default:
        return Icons.sports;
    }
  }
}

class _ReviewCard extends StatelessWidget {
  final Map<String, dynamic> review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final userId = review['user_id']?.toString() ?? '';
    final courtName = review['court_name']?.toString() ?? '';
    final rating = (review['rating'] as num?)?.toInt() ?? 0;
    final comment = review['comment']?.toString() ?? '';
    final createdAt = review['created_at']?.toString() ?? '';
    final dateStr = createdAt.length >= 10 ? createdAt.substring(0, 10) : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE0E3E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: const Color(0xFF003EC7).withValues(alpha: 0.1),
                child: Text(
                  userId.isNotEmpty ? userId[0].toUpperCase() : '?',
                  style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(userId, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    if (courtName.isNotEmpty)
                      Text(courtName, style: const TextStyle(color: Color(0xFF515F74), fontSize: 11)),
                  ],
                ),
              ),
              if (dateStr.isNotEmpty)
                Text(dateStr, style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < 5; i++)
                Icon(
                  i < rating ? Icons.star : Icons.star_border,
                  size: 16,
                  color: i < rating ? Colors.amber[700] : Colors.grey[400],
                ),
            ],
          ),
          if (comment.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(comment, style: const TextStyle(color: Color(0xFF374151), height: 1.4)),
          ],
        ],
      ),
    );
  }
}
