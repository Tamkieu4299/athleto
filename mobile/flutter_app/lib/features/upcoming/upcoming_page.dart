import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../../shared/notification_scheduler.dart';
import '../sessions/session_group_page.dart';

class UpcomingPage extends ConsumerStatefulWidget {
  const UpcomingPage({super.key});

  @override
  ConsumerState<UpcomingPage> createState() => _UpcomingPageState();
}

class _UpcomingPageState extends ConsumerState<UpcomingPage> {
  bool _remindersScheduled = false;

  @override
  Widget build(BuildContext context) {
    final sessionsAsync = ref.watch(mySessionsProvider);
    final bookingsAsync = ref.watch(bookingsProvider);

    final sessions = sessionsAsync.valueOrNull ?? [];
    final bookings = bookingsAsync.valueOrNull ?? [];

    // Schedule reminders for all upcoming sessions (once per load)
    if (sessions.isNotEmpty && !_remindersScheduled) {
      _remindersScheduled = true;
      for (final s in sessions) {
        final startsAt = s['starts_at']?.toString();
        final title = s['title']?.toString() ?? 'Session';
        final sid = s['id']?.toString();
        if (startsAt != null && sid != null) {
          final dt = DateTime.tryParse(startsAt);
          if (dt != null && dt.isAfter(DateTime.now())) {
            NotificationScheduler.scheduleSessionReminders(
              sessionId: sid,
              title: title,
              startsAt: dt,
            );
          }
        }
      }
    }

    final now = DateTime.now();
    final todaySessions = <Map<String, dynamic>>[];
    final weekSessions = <Map<String, dynamic>>[];
    final laterSessions = <Map<String, dynamic>>[];

    for (final s in sessions) {
      final startsAt = _parseDateTime(s['starts_at']?.toString());
      if (startsAt == null) continue;
      if (_isToday(startsAt, now)) {
        todaySessions.add(s);
      } else if (startsAt.difference(now).inDays < 7) {
        weekSessions.add(s);
      } else {
        laterSessions.add(s);
      }
    }

    final courtBookings = bookings.where((b) => b['court_id'] != null).toList();

    final hasSessions = todaySessions.isNotEmpty || weekSessions.isNotEmpty || laterSessions.isNotEmpty;
    final hasBookings = courtBookings.isNotEmpty;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildHeader(context),
        const SizedBox(height: 16),
        _buildSummaryCard(sessions.length, courtBookings.length),
        if (!hasSessions && !hasBookings)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Column(
              children: [
                Icon(Icons.event_available_outlined, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text('Nothing scheduled yet', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                const SizedBox(height: 8),
                Text('Join a session or book a court to get started!', style: TextStyle(color: Colors.grey[500])),
              ],
            ),
          ),
        if (todaySessions.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('Today', Colors.deepOrange),
          const SizedBox(height: 12),
          ...todaySessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SessionCard(session: s),
              )),
        ],
        if (weekSessions.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('This Week', const Color(0xFF003EC7)),
          const SizedBox(height: 12),
          ...weekSessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SessionCard(session: s),
              )),
        ],
        if (laterSessions.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('Later', const Color(0xFF515F74)),
          const SizedBox(height: 12),
          ...laterSessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _SessionCard(session: s),
              )),
        ],
        if (courtBookings.isNotEmpty) ...[
          const SizedBox(height: 24),
          _buildSectionHeader('Court Bookings', const Color(0xFF005A3C)),
          const SizedBox(height: 12),
          ...courtBookings.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CourtBookingCard(booking: b),
              )),
        ],
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Schedule',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Upcoming sessions and court bookings at a glance.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(int sessionCount, int bookingCount) {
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
      child: Row(
        children: [
          Expanded(
            child: _MiniStat(label: 'Sessions', value: sessionCount.toString()),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _MiniStat(label: 'Bookings', value: bookingCount.toString()),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
      ],
    );
  }

  DateTime? _parseDateTime(String? value) {
    if (value == null || value.isEmpty) return null;
    return DateTime.tryParse(value);
  }

  bool _isToday(DateTime dt, DateTime now) {
    return dt.year == now.year && dt.month == now.month && dt.day == now.day;
  }
}

class _SessionCard extends StatelessWidget {
  final Map<String, dynamic> session;
  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final title = session['title']?.toString() ?? 'Session';
    final sportType = session['sport_type']?.toString() ?? '';
    final startsAt = session['starts_at']?.toString() ?? '';
    final hostName = session['host_name']?.toString() ?? 'Host';
    final participantCount = session['participant_count'] ?? 0;
    final capacity = session['capacity'] ?? 0;
    final approvalMode = session['approval_mode']?.toString() ?? 'auto_accept';
    final approvalLabel = approvalMode == 'manual_verify' ? 'Approval required' : 'Open';
    final timeDisplay = startsAt.length >= 16 ? startsAt.substring(11, 16) : '';
    final dateDisplay = startsAt.length >= 10 ? startsAt.substring(5, 10) : '';
    final sessionId = session['id']?.toString() ?? '';

    return GestureDetector(
      onTap: () {
        if (sessionId.isEmpty) return;
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SessionGroupPage(sessionId: sessionId, sessionTitle: title),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFC3C5D9)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF003EC7).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    dateDisplay,
                    style: const TextStyle(
                      color: Color(0xFF003EC7),
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  Text(
                    timeDisplay,
                    style: const TextStyle(
                      color: Color(0xFF003EC7),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.sports_soccer, size: 13, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        sportType,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(width: 10),
                      Icon(Icons.person_outline, size: 13, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        hostName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      _buildBadge('$participantCount/$capacity', const Color(0xFF003EC7)),
                      const SizedBox(width: 8),
                      _buildBadge(approvalLabel, approvalMode == 'manual_verify'
                          ? const Color(0xFFD97706)
                          : const Color(0xFF005A3C)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}

class _CourtBookingCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  const _CourtBookingCard({required this.booking});

  @override
  Widget build(BuildContext context) {
    final courtId = booking['court_id']?.toString() ?? '';
    final startTime = booking['start_time']?.toString() ?? '';
    final endTime = booking['end_time']?.toString() ?? '';
    final status = booking['status']?.toString() ?? 'pending';
    final isConfirmed = status == 'confirmed';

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
              color: const Color(0xFF005A3C).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.sports_tennis, color: Color(0xFF005A3C)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Court ${courtId.length > 8 ? courtId.substring(courtId.length - 6) : courtId}',
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  '${startTime.length >= 16 ? startTime.substring(5, 16) : startTime} — ${endTime.length >= 16 ? endTime.substring(11, 16) : endTime}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isConfirmed ? const Color(0xFFEAF8F2) : const Color(0xFFE3E8FF),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status[0].toUpperCase() + status.substring(1),
              style: TextStyle(
                color: isConfirmed ? const Color(0xFF005A3C) : const Color(0xFF003EC7),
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

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  const _MiniStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        ],
      ),
    );
  }
}
