import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../courts/court_detail_page.dart';
import '../courts/venue_profile_page.dart';
import 'booking_manager_page.dart';
import 'court_editor_page.dart';
import 'court_posts_page.dart';
import 'venue_editor_page.dart';

class MyCourtsPage extends ConsumerWidget {
  const MyCourtsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (!auth.isManager) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Courts')),
        body: const Center(child: Text('Access restricted to venue managers.')),
      );
    }
    final venuesAsync = ref.watch(managedVenuesProvider);
    final statsAsync = ref.watch(managerStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Courts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const VenueEditorPage()),
            ),
          ),
        ],
      ),
      body: venuesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
              const SizedBox(height: 12),
              Text('Failed to load venues', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: () => ref.invalidate(managedVenuesProvider),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        data: (venues) {
          if (venues.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storefront_outlined, size: 64, color: Color(0xFF515F74)),
                  const SizedBox(height: 16),
                  Text(
                    'No venues yet',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: const Color(0xFF515F74)),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Create your first venue to start managing courts.',
                    style: TextStyle(color: Color(0xFF737688)),
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const VenueEditorPage()),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Create Venue'),
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _StatsSection(statsAsync: statsAsync),
              const SizedBox(height: 20),
              ...venues.map(
                (venue) => _VenueSection(venue: venue),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatsSection extends StatelessWidget {
  final AsyncValue<Map<String, dynamic>> statsAsync;
  const _StatsSection({required this.statsAsync});

  @override
  Widget build(BuildContext context) {
    return statsAsync.when(
      loading: () => const SizedBox(height: 80, child: Center(child: CircularProgressIndicator())),
      error: (_, __) => const SizedBox.shrink(),
      data: (stats) {
        if (stats.isEmpty) return const SizedBox.shrink();
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF003EC7), Color(0xFF0052FF)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Manager Dashboard',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _MiniStat(label: 'Venues', value: '${stats['total_venues'] ?? 0}')),
                  const SizedBox(width: 12),
                  Expanded(child: _MiniStat(label: 'Courts', value: '${stats['total_courts'] ?? 0}')),
                  const SizedBox(width: 12),
                  Expanded(child: _MiniStat(label: 'Bookings', value: '${stats['upcoming_bookings'] ?? 0}')),
                  const SizedBox(width: 12),
                  Expanded(child: _MiniStat(label: 'Pending', value: '${stats['pending_confirmations'] ?? 0}')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}

class _VenueSection extends ConsumerWidget {
  final Map<String, dynamic> venue;
  const _VenueSection({required this.venue});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courts = ref.watch(courtsProvider).valueOrNull ?? const [];
    final venueCourts = courts.where((c) => c['venue_id']?.toString() == venue['id']).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Venue header — tap to open venue profile
          GestureDetector(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => VenueProfilePage(venueId: venue['id'] as String)),
            ),
            child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF003EC7).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.storefront, color: Color(0xFF003EC7)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(venue['name']?.toString() ?? '', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 2),
                      Text(venue['address']?.toString() ?? '', style: const TextStyle(color: Color(0xFF515F74))),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: venue['status'] == 'active' ? const Color(0xFFEAF8F2) : const Color(0xFFFEF3CD),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    venue['status']?.toString() ?? 'active',
                    style: TextStyle(
                      color: venue['status'] == 'active' ? const Color(0xFF005A3C) : const Color(0xFF856404),
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          ), // GestureDetector close
          // Venue actions
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => VenueEditorPage(venue: venue)),
                    ),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CourtEditorPage(venueId: venue['id'] as String)),
                    ),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text('Add Court'),
                  ),
                ),
              ],
            ),
          ),
          // Courts under this venue
          if (venueCourts.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Text('Courts (${venueCourts.length})', style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF515F74))),
            ),
            ...venueCourts.map((court) => _CourtRow(court: court, venueId: venue['id'] as String)),
          ],
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}

class _CourtRow extends StatelessWidget {
  final Map<String, dynamic> court;
  final String venueId;
  const _CourtRow({required this.court, required this.venueId});

  @override
  Widget build(BuildContext context) {
    final isOpen = court['status']?.toString() == 'open';
    return ListTile(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => CourtDetailPage(courtId: court['id'] as String)),
      ),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: isOpen ? const Color(0xFFEAF8F2) : const Color(0xFFFEF3CD),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          isOpen ? Icons.sports_tennis : Icons.build,
          size: 18,
          color: isOpen ? const Color(0xFF005A3C) : const Color(0xFF856404),
        ),
      ),
      title: Text(court['name']?.toString() ?? 'Court', style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        '${court['sport_type'] ?? ''} · ${court['surface_type'] ?? ''} · ${court['price_per_hour'] != null ? '\$${court['price_per_hour']}/hr' : ''}',
        style: const TextStyle(color: Color(0xFF515F74), fontSize: 12),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.article_outlined, size: 20),
            color: const Color(0xFF737688),
            tooltip: 'Manage Posts',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CourtPostsPage(
                  courtId: court['id'] as String,
                  courtName: court['name']?.toString() ?? 'Court',
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month, size: 20),
            color: const Color(0xFF003EC7),
            tooltip: 'Manage Bookings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BookingManagerPage(
                  courtId: court['id'] as String,
                  courtName: court['name']?.toString() ?? 'Court',
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit, size: 20),
            color: const Color(0xFF737688),
            tooltip: 'Edit Court',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CourtEditorPage(venueId: venueId, court: court),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
