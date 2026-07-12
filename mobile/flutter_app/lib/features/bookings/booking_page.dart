import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class BookingPage extends ConsumerWidget {
  final List<Map<String, dynamic>> bookings;

  const BookingPage({
    super.key,
    this.bookings = const [],
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final apiBookings = ref.watch(bookingsProvider).valueOrNull ?? const [];

    final courtBookings = apiBookings.where((b) => b['court_id'] != null).toList();
    final sessionBookings = bookings.isNotEmpty
        ? bookings
        : apiBookings.where((b) => b['court_id'] == null).toList().map((b) => {
              'title': b['title']?.toString() ?? 'Booking',
              'meta': b['meta']?.toString() ?? '${b['session_id'] ?? ''} • ${b['start_time'] ?? ''}',
              'status': b['status']?.toString() ?? 'Pending',
              'accent': b['status']?.toString() == 'confirmed' ? const Color(0xFF005A3C) : const Color(0xFF003EC7),
              'icon': Icons.calendar_month,
            }).toList();

    final totalConfirmed = apiBookings.where((b) => b['status']?.toString() == 'confirmed').length;
    final totalPending = apiBookings.where((b) => b['status']?.toString() == 'pending').length;
    final totalCourts = courtBookings.length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const _Header(),
        const SizedBox(height: 16),
        _BookingSummaryCard(
          confirmed: totalConfirmed.toString(),
          pending: totalPending.toString(),
          courts: totalCourts.toString(),
        ),
        if (courtBookings.isNotEmpty) ...[
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Court Bookings'),
          const SizedBox(height: 12),
          ...courtBookings.map(
            (booking) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _BookingCard(
                title: _formatCourtName(booking['court_id']?.toString() ?? ''),
                meta: '${booking['start_time']?.toString()?.substring(0, 16) ?? ''} — ${booking['end_time']?.toString()?.substring(11, 16) ?? ''}',
                status: booking['status']?.toString() ?? 'pending',
                accent: booking['status']?.toString() == 'confirmed' ? const Color(0xFF005A3C) : const Color(0xFF003EC7),
                icon: Icons.sports_tennis,
              ),
            ),
          ),
        ],
        if (sessionBookings.isNotEmpty) ...[
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Session Bookings'),
          const SizedBox(height: 12),
          ...sessionBookings.map(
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
        if (courtBookings.isEmpty && sessionBookings.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(Icons.event_available_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('No bookings yet', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                const SizedBox(height: 8),
                Text('Discover courts and book your first session!', style: TextStyle(color: Colors.grey[500])),
              ],
            ),
          ),
      ],
    );
  }

  String _formatCourtName(String courtId) {
    if (courtId.length > 12) return 'Court ${courtId.substring(courtId.length - 4)}';
    return 'Court $courtId';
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
          'Track your court reservations and session bookings in one place.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }
}

class _BookingSummaryCard extends StatelessWidget {
  final String confirmed;
  final String pending;
  final String courts;
  const _BookingSummaryCard({required this.confirmed, required this.pending, required this.courts});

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
            'Booking Queue',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
          ),
          const SizedBox(height: 6),
          const Text(
            'Track approvals, confirmed slots, and court reservations.',
            style: TextStyle(color: Colors.white70, height: 1.35),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _MiniStat(label: 'Confirmed', value: confirmed)),
              const SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Pending', value: pending)),
              const SizedBox(width: 12),
              Expanded(child: _MiniStat(label: 'Courts', value: courts)),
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
    final isPending = status == 'pending' || status == 'Pending';
    final displayStatus = status[0].toUpperCase() + status.substring(1);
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
              color: accent.withValues(alpha: 0.12),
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
                Text(meta, style: const TextStyle(color: Color(0xFF515F74)), maxLines: 1, overflow: TextOverflow.ellipsis),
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
              displayStatus,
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
