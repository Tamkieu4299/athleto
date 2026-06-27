import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/login_dialog.dart';
import '../../state/app_state.dart';

class CourtPage extends ConsumerWidget {
  const CourtPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final courts = ref.watch(courtsProvider).valueOrNull ?? const [
      {'name': 'Sunset Park Court', 'sport_type': 'Basketball', 'skill_level': 'Intermediate', 'status': 'open', 'location': {'name': 'Brooklyn, NY'}},
      {'name': 'Central Courts', 'sport_type': 'Tennis', 'skill_level': 'All levels', 'status': 'open', 'location': {'name': 'Downtown'}},
      {'name': 'Riverside Arena', 'sport_type': 'Multi-sport', 'skill_level': 'Competitive', 'status': 'maintenance', 'location': {'name': 'Riverside'}},
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(),
        const SizedBox(height: 16),
        const _SearchBox(),
        const SizedBox(height: 12),
        const _FilterRow(),
        const SizedBox(height: 20),
        ...courts.map(
          (court) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _CourtCard(
              name: court['name']?.toString() ?? 'Court',
              meta: '${court['sport_type']?.toString() ?? ''} · ${court['location'] is Map ? (court['location'] as Map)['name']?.toString() ?? '' : ''}',
              rating: court['skill_level']?.toString() ?? 'All levels',
              reviews: court['status']?.toString() ?? 'open',
              badge: court['status']?.toString() ?? 'Open',
              isAuthenticated: auth.isAuthenticated,
              onBookNow: () async {
                final client = ref.read(apiClientProvider);
                try {
                  await client.createBooking(auth.accessToken!, {
                    'court_id': court['id'] ?? 'court_1',
                    'start_time': DateTime.now().toIso8601String(),
                    'end_time': DateTime.now().add(const Duration(hours: 1)).toIso8601String(),
                  });
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Booking confirmed!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to book')),
                    );
                  }
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Courts',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Register venues, open courts, and make bookable slots visible to players nearby.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE0E3E5)),
      ),
      child: const Row(
        children: [
          Icon(Icons.search, color: Color(0xFF737688)),
          SizedBox(width: 12),
          Expanded(
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search courts or sport...',
                border: InputBorder.none,
              ),
            ),
          ),
          Icon(Icons.tune, color: Color(0xFF003EC7)),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  const _FilterRow();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: const [
        _FilterChip(label: 'Nearby'),
        _FilterChip(label: 'Indoor'),
        _FilterChip(label: 'Outdoor'),
        _FilterChip(label: 'Open Now'),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  const _FilterChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: const Color(0xFFE3E8FF),
      label: Text(
        label,
        style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _CourtCard extends StatelessWidget {
  final String name;
  final String meta;
  final String rating;
  final String reviews;
  final String badge;
  final bool isAuthenticated;
  final VoidCallback? onBookNow;

  const _CourtCard({
    required this.name,
    required this.meta,
    required this.rating,
    required this.reviews,
    required this.badge,
    required this.isAuthenticated,
    this.onBookNow,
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
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF003EC7),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.sports_tennis, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(meta, style: const TextStyle(color: Color(0xFF515F74))),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF8F2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    color: Color(0xFF005A3C),
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [Color(0xFFE3E8FF), Color(0xFFF7F9FB)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              border: Border.all(color: const Color(0xFFE5E9F2)),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 14,
                  top: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.85),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star, size: 14, color: Color(0xFF003EC7)),
                        const SizedBox(width: 4),
                        Text('$rating ($reviews)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const Center(
                  child: Icon(Icons.location_on, size: 52, color: Color(0xFF003EC7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    if (!isAuthenticated) {
                      showLoginRequiredDialog(context);
                    }
                  },
                  child: const Text('View Details'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    if (!isAuthenticated) {
                      showLoginRequiredDialog(context);
                      return;
                    }
                    onBookNow?.call();
                  },
                  child: const Text('Book Now'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
