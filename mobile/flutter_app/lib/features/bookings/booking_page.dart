import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class BookingPage extends ConsumerWidget {
  final List<Map<String, dynamic>> bookings;

  const BookingPage({
    super.key,
    this.bookings = const [
      {'title': 'Court Booking', 'meta': 'Confirmed • Today 5:30 PM • Sunset Park Court', 'status': 'Confirmed', 'accent': Color(0xFF005A3C), 'icon': Icons.calendar_month},
      {'title': 'Session Approval', 'meta': 'Pending • Host review required • Tennis Challenge', 'status': 'Pending', 'accent': Color(0xFF003EC7), 'icon': Icons.groups},
      {'title': 'Class Reservation', 'meta': 'Confirmed • Saturday 10:00 AM • Coach Workspace', 'status': 'Confirmed', 'accent': Color(0xFF0D1C2F), 'icon': Icons.school},
    ],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallbackBookings = ref.watch(bookingsProvider).valueOrNull ?? const [];
    final List<Map<String, dynamic>> items = bookings.isNotEmpty ? bookings : fallbackBookings
        .map(
          (booking) => {
            'title': booking['title']?.toString() ?? 'Booking',
            'meta': booking['meta']?.toString() ?? '${booking['court_id']?.toString() ?? ''} • ${booking['start_time']?.toString() ?? ''}',
            'status': booking['status']?.toString() ?? 'Pending',
            'accent': booking['status']?.toString() == 'confirmed' ? const Color(0xFF005A3C) : const Color(0xFF003EC7),
            'icon': Icons.calendar_month,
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
        const SizedBox(height: 16),
        const _BookingSummaryCard(),
        const SizedBox(height: 16),
        _SectionTitle(title: 'Upcoming bookings'),
        const SizedBox(height: 12),
        ...items.map(
          (booking) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _BookingCard(
              title: booking['title']?.toString() ?? '',
              meta: booking['meta']?.toString() ?? '',
              status: booking['status']?.toString() ?? 'Pending',
              accent: booking['accent'] as Color? ?? const Color(0xFF003EC7),
              icon: booking['icon'] as IconData? ?? Icons.calendar_month,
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
          'Bookings',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'See your booking queue, approvals, and court reservations in one place.',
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
                hintText: 'Search bookings, courts, or sessions...',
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
        _FilterChip(label: 'All'),
        _FilterChip(label: 'Confirmed'),
        _FilterChip(label: 'Pending'),
        _FilterChip(label: 'Courts'),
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

class _BookingSummaryCard extends StatelessWidget {
  const _BookingSummaryCard();

  @override
  Widget build(BuildContext context) {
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
            color: Colors.blue.withOpacity(0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Queue',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
          ),
          SizedBox(height: 6),
          Text(
            'Track approvals, confirmed slots, and court reservations in one place.',
            style: TextStyle(color: Colors.white70, height: 1.35),
          ),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MiniStat(label: 'Confirmed', value: '18')),
              SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Pending', value: '4')),
              SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Courts', value: '12')),
            ],
          ),
        ],
      ),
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
        color: Colors.white.withOpacity(0.12),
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

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final String title;
  final String meta;
  final String status;
  final Color accent;
  final IconData icon;

  const _BookingCard({
    required this.title,
    required this.meta,
    required this.status,
    required this.accent,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = status == 'Pending';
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
            child: Icon(icon, color: accent),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isPending ? const Color(0xFFE3E8FF) : const Color(0xFFEAF8F2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              style: TextStyle(
                color: isPending ? const Color(0xFF003EC7) : const Color(0xFF005A3C),
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
        ],
      ),
    );
  }
}
