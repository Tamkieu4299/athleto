import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class SearchPage extends ConsumerWidget {
  final List<Map<String, dynamic>> nearbyCourts;
  final List<Map<String, dynamic>> popularSessions;

  const SearchPage({
    super.key,
    this.nearbyCourts = const [
      {'title': 'Sunset Park Court', 'meta': 'Basketball · Brooklyn, NY · 1.2 km'},
      {'title': 'Central Courts', 'meta': 'Tennis · Downtown · 2.8 km'},
    ],
    this.popularSessions = const [
      {'title': '3v3 Night Run', 'meta': 'Intermediate · Today 6:30 PM'},
      {'title': 'Singles Challenge', 'meta': 'Pro · Saturday 10:00 AM'},
    ],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallbackCourts = ref.watch(courtsProvider).valueOrNull ?? const [];
    final fallbackSessions = ref.watch(sessionsProvider).valueOrNull ?? const [];
    final List<Map<String, dynamic>> courts = nearbyCourts.isNotEmpty ? nearbyCourts : fallbackCourts
        .map(
          (court) => {
            'title': court['name']?.toString() ?? court['title']?.toString() ?? '',
            'meta': '${court['sport_type']?.toString() ?? ''} · ${court['location'] is Map ? (court['location'] as Map)['name']?.toString() ?? '' : court['meta']?.toString() ?? ''}',
          },
        )
        .toList();
    final List<Map<String, dynamic>> sessions = popularSessions.isNotEmpty
        ? popularSessions
        : fallbackSessions
            .map(
              (session) => {
                'title': session['title']?.toString() ?? '',
                'meta': '${session['sport_type']?.toString() ?? ''} · ${session['skill_level']?.toString() ?? ''}',
              },
            )
            .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Header(),
        const SizedBox(height: 16),
        const _SearchBox(),
        const SizedBox(height: 16),
        const _FilterRow(),
        const SizedBox(height: 20),
        _ResultsSection(
          title: 'Nearby courts',
          items: courts
              .map(
                (item) => _ResultItem(
                  title: item['title']?.toString() ?? '',
                  meta: item['meta']?.toString() ?? '',
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 20),
        _ResultsSection(
          title: 'Popular sessions',
          items: sessions
              .map(
                (item) => _ResultItem(
                  title: item['title']?.toString() ?? '',
                  meta: item['meta']?.toString() ?? '',
                ),
              )
              .toList(),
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
          'Explore',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Search by location, sport, or skill level and jump straight into the action.',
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
                hintText: 'Search by location, sport, or skill level...',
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
        _FilterChip(label: 'Location'),
        _FilterChip(label: 'Sport'),
        _FilterChip(label: 'Skill Level'),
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

class _ResultsSection extends StatelessWidget {
  final String title;
  final List<_ResultItem> items;
  const _ResultsSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: item,
          ),
        ),
      ],
    );
  }
}

class _ResultItem extends StatelessWidget {
  final String title;
  final String meta;
  const _ResultItem({required this.title, required this.meta});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF003EC7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.location_on, color: Colors.white),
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
          const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
        ],
      ),
    );
  }
}
