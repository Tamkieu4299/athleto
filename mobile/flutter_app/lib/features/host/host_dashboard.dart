import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../chat/chat_detail_page.dart';

class HostDashboard extends ConsumerStatefulWidget {
  const HostDashboard({super.key});

  @override
  ConsumerState<HostDashboard> createState() => _HostDashboardState();
}

class _HostDashboardState extends ConsumerState<HostDashboard> {
  String? _error;

  @override
  Widget build(BuildContext context) {
    final hostedAsync = ref.watch(hostedSessionsProvider);
    final sessions = hostedAsync.valueOrNull ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Host Dashboard'),
        actions: [
          IconButton(
            onPressed: () => ref.invalidate(hostedSessionsProvider),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: hostedAsync.isLoading && sessions.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : hostedAsync.hasError
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.red),
                      const SizedBox(height: 12),
                      Text('Failed to load sessions', style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () => ref.invalidate(hostedSessionsProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => ref.invalidate(hostedSessionsProvider),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeader(context),
                      const SizedBox(height: 16),
                      _buildSummaryCard(sessions),
                      if (sessions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 48),
                          child: Column(
                            children: [
                              Icon(Icons.campaign_outlined, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text('No hosted sessions', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                              const SizedBox(height: 8),
                              Text('Create a session from the Host tab to get started!', style: TextStyle(color: Colors.grey[500])),
                            ],
                          ),
                        ),
                      if (_error != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 13)),
                        ),
                      ...sessions.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: _HostedSessionCard(
                              session: s,
                              onAccept: (userId) => _updateParticipant(s['id'], userId, 'accepted'),
                              onReject: (userId) => _updateParticipant(s['id'], userId, 'rejected'),
                              onOpenChat: () => _openChat(context, s['id']),
                            ),
                          )),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Sessions',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Manage participants, approve join requests, and track your hosted sessions.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(List<Map<String, dynamic>> sessions) {
    final totalSessions = sessions.length;
    final totalPending = sessions.fold<int>(0, (sum, s) => sum + (s['pending_count'] as int? ?? 0));
    final totalParticipants = sessions.fold<int>(0, (sum, s) => sum + (s['participant_count'] as int? ?? 0));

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
          Expanded(child: _MiniStat(label: 'Sessions', value: totalSessions.toString())),
          const SizedBox(width: 12),
          Expanded(child: _MiniStat(label: 'Players', value: totalParticipants.toString())),
          const SizedBox(width: 12),
          Expanded(child: _MiniStat(label: 'Pending', value: totalPending.toString())),
        ],
      ),
    );
  }

  Future<void> _updateParticipant(String sessionId, String userId, String status) async {
    final auth = ref.read(authProvider);
    if (auth.accessToken == null) return;

    setState(() {
      _error = null;
    });

    try {
      final client = ref.read(apiClientProvider);
      await client.updateParticipantStatus(sessionId, userId, status, auth.accessToken!);
      ref.invalidate(hostedSessionsProvider);
    } catch (e) {
      setState(() => _error = 'Action failed: $e');
    }
  }

  void _openChat(BuildContext context, String sessionId) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatDetailPage(sessionId: sessionId, title: 'Session Chat'),
      ),
    );
  }
}

class _HostedSessionCard extends StatelessWidget {
  final Map<String, dynamic> session;
  final void Function(String userId) onAccept;
  final void Function(String userId) onReject;
  final VoidCallback onOpenChat;

  const _HostedSessionCard({
    required this.session,
    required this.onAccept,
    required this.onReject,
    required this.onOpenChat,
  });

  @override
  Widget build(BuildContext context) {
    final title = session['title']?.toString() ?? 'Session';
    final sportType = session['sport_type']?.toString() ?? '';
    final startsAt = session['starts_at']?.toString() ?? '';
    final approvalMode = session['approval_mode']?.toString() ?? 'auto_accept';
    final participantCount = session['participant_count'] ?? 0;
    final pendingCount = session['pending_count'] ?? 0;
    final capacity = session['capacity'] ?? 0;
    final participants = (session['participants'] as List?) ?? [];
    final timeDisplay = startsAt.length >= 16 ? '${startsAt.substring(5, 10)} ${startsAt.substring(11, 16)}' : startsAt;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF003EC7).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.campaign, color: Color(0xFF003EC7)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(height: 4),
                      Text(
                        '$sportType · $timeDisplay',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onOpenChat,
                  icon: const Icon(Icons.chat_bubble_outline, color: Color(0xFF003EC7)),
                  tooltip: 'Open group chat',
                ),
              ],
            ),
          ),

          // Stats row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildBadge('$participantCount/$capacity joined', const Color(0xFF003EC7)),
                const SizedBox(width: 8),
                if (approvalMode == 'manual_verify')
                  _buildBadge('Approval mode', const Color(0xFFD97706)),
                if (pendingCount > 0) ...[
                  const SizedBox(width: 8),
                  _buildBadge('$pendingCount pending', const Color(0xFFDC2626)),
                ],
              ],
            ),
          ),

          // Pending participants
          if (pendingCount > 0) ...[
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'PENDING REQUESTS',
                style: TextStyle(
                  color: Color(0xFF515F74),
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...participants.where((p) => p['join_status']?.toString() == 'pending').map(
                  (p) => _PendingParticipantRow(
                    participant: p,
                    onAccept: () => onAccept(p['user_id']?.toString() ?? ''),
                    onReject: () => onReject(p['user_id']?.toString() ?? ''),
                  ),
                ),
            const SizedBox(height: 8),
          ],

          // All participants
          if (participants.isNotEmpty) ...[
            const Divider(height: 1, indent: 16, endIndent: 16),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ALL PARTICIPANTS',
                    style: TextStyle(
                      color: Color(0xFF515F74),
                      fontWeight: FontWeight.w800,
                      fontSize: 11,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...participants.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: _statusColor(p['join_status']?.toString()).withValues(alpha: 0.15),
                            child: Text(
                              (p['user_id']?.toString() ?? '?')[0].toUpperCase(),
                              style: TextStyle(
                                color: _statusColor(p['join_status']?.toString()),
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              p['user_id']?.toString() ?? '',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: _statusColor(p['join_status']?.toString()).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              p['join_status']?.toString() ?? '',
                              style: TextStyle(
                                color: _statusColor(p['join_status']?.toString()),
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }

  Color _statusColor(String? status) {
    switch (status) {
      case 'accepted':
        return const Color(0xFF005A3C);
      case 'pending':
        return const Color(0xFFD97706);
      case 'rejected':
        return const Color(0xFFDC2626);
      default:
        return const Color(0xFF515F74);
    }
  }
}

class _PendingParticipantRow extends StatelessWidget {
  final Map<String, dynamic> participant;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  const _PendingParticipantRow({
    required this.participant,
    required this.onAccept,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final userId = participant['user_id']?.toString() ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFFD97706).withValues(alpha: 0.15),
            child: Text(
              userId.isNotEmpty ? userId[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Color(0xFFD97706),
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userId,
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                ),
                const Text(
                  'Wants to join',
                  style: TextStyle(color: Color(0xFF515F74), fontSize: 12),
                ),
              ],
            ),
          ),
          _ActionChip(
            label: 'Accept',
            color: const Color(0xFF005A3C),
            onTap: onAccept,
          ),
          const SizedBox(width: 8),
          _ActionChip(
            label: 'Reject',
            color: const Color(0xFFDC2626),
            onTap: onReject,
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 12,
          ),
        ),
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
