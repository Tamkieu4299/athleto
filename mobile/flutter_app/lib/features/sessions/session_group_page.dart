import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../chat/chat_detail_page.dart';

class SessionGroupPage extends ConsumerStatefulWidget {
  final String sessionId;
  final String sessionTitle;
  const SessionGroupPage({super.key, required this.sessionId, required this.sessionTitle});

  @override
  ConsumerState<SessionGroupPage> createState() => _SessionGroupPageState();
}

class _SessionGroupPageState extends ConsumerState<SessionGroupPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  Map<String, dynamic>? _session;
  List<Map<String, dynamic>> _participants = [];
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final client = ref.read(apiClientProvider);
    final auth = ref.read(authProvider);
    final token = auth.accessToken;
    if (token == null) return;

    setState(() { _loading = true; _error = null; });

    try {
      final results = await Future.wait([
        client.getSession(widget.sessionId, token),
        client.getSessionParticipants(widget.sessionId, token),
        client.getSessionPosts(widget.sessionId),
        client.getSessionReviews(widget.sessionId),
      ]);
      if (mounted) {
        setState(() {
          _session = results[0] as Map<String, dynamic>;
          _participants = (results[1] as List).whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList();
          _posts = (results[2] as List).whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList();
          _reviews = (results[3] as List).whereType<Map>().map((m) => m.map((k, v) => MapEntry(k.toString(), v))).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _joinSession() async {
    final client = ref.read(apiClientProvider);
    final auth = ref.read(authProvider);
    final token = auth.accessToken;
    if (token == null) return;

    try {
      await client.joinSession(widget.sessionId, token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Joined successfully!')),
        );
      }
    } catch (e) {
      final msg = e.toString();
      // 409 = already joined — not a real error, just refresh
      if (!msg.contains('409') && !msg.contains('Already') && !msg.contains('already') && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to join: $e')),
        );
        return;
      }
    }
    // Always reload so the button updates to "Leave" / "You're the host"
    _loadData();
    ref.invalidate(mySessionsProvider);
  }

  Future<void> _leaveSession() async {
    final client = ref.read(apiClientProvider);
    final auth = ref.read(authProvider);
    final token = auth.accessToken;
    final userId = auth.user?['user_id']?.toString();
    if (token == null || userId == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Leave session?'),
        content: const Text('You won\'t be able to rejoin unless there\'s a free slot.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await client.leaveSession(widget.sessionId, userId, token);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You left the session')),
        );
        _loadData();
        ref.invalidate(mySessionsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to leave: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.sessionTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_error != null || _session == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.sessionTitle)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
              const SizedBox(height: 12),
              Text('Failed to load session', style: TextStyle(color: Colors.grey[600])),
              const SizedBox(height: 8),
              FilledButton(onPressed: _loadData, child: const Text('Retry')),
            ],
          ),
        ),
      );
    }

    final session = _session!;
    final title = session['title']?.toString() ?? widget.sessionTitle;
    final sportType = session['sport_type']?.toString() ?? '';
    final skillLevel = session['skill_level']?.toString() ?? '';
    final startsAt = session['starts_at']?.toString() ?? '';
    final endsAt = session['ends_at']?.toString() ?? '';
    final capacity = session['capacity'] ?? 0;
    final approvalMode = session['approval_mode']?.toString() ?? 'auto_accept';
    final hostUserId = session['host_user_id']?.toString() ?? '';
    final location = session['location'] as Map<String, dynamic>?;
    final locationName = location?['name']?.toString() ?? location?['address']?.toString() ?? '';
    final acceptedCount = _participants.where((p) => p['join_status']?.toString() == 'accepted').length;
    final pendingCount = _participants.where((p) => p['join_status']?.toString() == 'pending').length;

    // Current user's status
    final auth = ref.read(authProvider);
    final currentUserId = auth.user?['user_id']?.toString();
    final isHost = currentUserId == hostUserId;
    final myParticipant = _participants.firstWhere(
      (p) => p['user_id']?.toString() == currentUserId,
      orElse: () => {},
    );
    final myStatus = myParticipant['join_status']?.toString();
    final isJoined = myStatus == 'accepted';
    final isPending = myStatus == 'pending';

    return Scaffold(
      appBar: AppBar(
        title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(onPressed: _loadData, icon: const Icon(Icons.refresh)),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF003EC7),
          unselectedLabelColor: const Color(0xFF515F74),
          indicatorColor: const Color(0xFF003EC7),
          tabs: const [
            Tab(text: 'Overview'),
            Tab(text: 'Chat'),
            Tab(text: 'Members'),
            Tab(text: 'Posts'),
            Tab(text: 'Reviews'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _OverviewTab(
            session: session,
            sportType: sportType,
            skillLevel: skillLevel,
            startsAt: startsAt,
            endsAt: endsAt,
            capacity: capacity,
            acceptedCount: acceptedCount,
            pendingCount: pendingCount,
            approvalMode: approvalMode,
            hostUserId: hostUserId,
            locationName: locationName,
            isHost: isHost,
            isJoined: isJoined,
            isPending: isPending,
            onJoin: _joinSession,
            onLeave: _leaveSession,
          ),
          ChatDetailPage(sessionId: widget.sessionId, title: title),
          _MembersTab(
            participants: _participants,
            hostUserId: hostUserId,
          ),
          _PostsTab(
            sessionId: widget.sessionId,
            posts: _posts,
            onRefresh: _loadData,
          ),
          _ReviewsTab(
            sessionId: widget.sessionId,
            reviews: _reviews,
            participants: _participants,
            onRefresh: _loadData,
          ),
        ],
      ),
    );
  }
}

// --- Overview Tab ---
class _OverviewTab extends StatelessWidget {
  final Map<String, dynamic> session;
  final String sportType, skillLevel, startsAt, endsAt, approvalMode, hostUserId, locationName;
  final int capacity, acceptedCount, pendingCount;
  final bool isHost, isJoined, isPending;
  final VoidCallback onJoin, onLeave;

  const _OverviewTab({
    required this.session,
    required this.sportType,
    required this.skillLevel,
    required this.startsAt,
    required this.endsAt,
    required this.capacity,
    required this.acceptedCount,
    required this.pendingCount,
    required this.approvalMode,
    required this.hostUserId,
    required this.locationName,
    required this.isHost,
    required this.isJoined,
    required this.isPending,
    required this.onJoin,
    required this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    final dateDisplay = startsAt.length >= 10 ? startsAt.substring(0, 10) : '';
    final startTime = startsAt.length >= 16 ? startsAt.substring(11, 16) : '';
    final endTime = endsAt.length >= 16 ? endsAt.substring(11, 16) : '';
    final fillPct = capacity > 0 ? (acceptedCount / capacity) : 0.0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        // Sport + level badges
        Row(
          children: [
            _Badge(text: sportType, color: const Color(0xFF003EC7)),
            const SizedBox(width: 8),
            _Badge(text: skillLevel, color: const Color(0xFF005A3C)),
            const SizedBox(width: 8),
            _Badge(
              text: approvalMode == 'auto_accept' ? 'Open join' : 'Approval required',
              color: approvalMode == 'auto_accept' ? const Color(0xFF005A3C) : const Color(0xFFD97706),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // Capacity bar
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F6),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Capacity', style: TextStyle(fontWeight: FontWeight.w700)),
                  Text('$acceptedCount / $capacity joined', style: const TextStyle(color: Color(0xFF515F74))),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: fillPct.toDouble(),
                  minHeight: 8,
                  backgroundColor: const Color(0xFFE0E3E5),
                  valueColor: AlwaysStoppedAnimation(
                    fillPct >= 1.0 ? const Color(0xFFDC2626) : const Color(0xFF003EC7),
                  ),
                ),
              ),
              if (pendingCount > 0) ...[
                const SizedBox(height: 8),
                Text('$pendingCount pending request${pendingCount > 1 ? 's' : ''}',
                    style: const TextStyle(color: Color(0xFFD97706), fontSize: 13)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Info rows
        _InfoRow(icon: Icons.calendar_today, label: dateDisplay),
        const SizedBox(height: 12),
        _InfoRow(icon: Icons.access_time, label: '$startTime — $endTime'),
        const SizedBox(height: 12),
        if (locationName.isNotEmpty) _InfoRow(icon: Icons.location_on_outlined, label: locationName),
        const SizedBox(height: 12),
        _InfoRow(icon: Icons.person_outline, label: 'Host: $hostUserId'),
        const SizedBox(height: 20),

        // Join / Leave button
        if (isHost)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF003EC7).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF003EC7).withValues(alpha: 0.2)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.star, size: 18, color: Color(0xFF003EC7)),
                SizedBox(width: 8),
                Text('You\'re the host', style: TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700)),
              ],
            ),
          )
        else if (isJoined || isPending)
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onLeave,
              icon: const Icon(Icons.exit_to_app, size: 18),
              label: Text(isPending ? 'Cancel request' : 'Leave session'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
                side: const BorderSide(color: Color(0xFFDC2626)),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          )
        else
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onJoin,
              icon: const Icon(Icons.add, size: 18),
              label: Text(approvalMode == 'auto_accept' ? 'Join session' : 'Request to join'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF003EC7),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
      ],
    );
  }
}

// --- Members Tab ---
class _MembersTab extends StatelessWidget {
  final List<Map<String, dynamic>> participants;
  final String hostUserId;
  const _MembersTab({required this.participants, required this.hostUserId});

  @override
  Widget build(BuildContext context) {
    final accepted = participants.where((p) => p['join_status']?.toString() == 'accepted').toList();
    final pending = participants.where((p) => p['join_status']?.toString() == 'pending').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Host
        const Text('HOST', style: TextStyle(color: Color(0xFF515F74), fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        _MemberTile(
          userId: hostUserId,
          displayName: hostUserId,
          badge: 'Host',
          badgeColor: const Color(0xFF003EC7),
          isHost: true,
        ),

        if (accepted.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('MEMBERS (${accepted.length})', style: const TextStyle(color: Color(0xFF515F74), fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          ...accepted.map((p) => _MemberTile(
            userId: p['user_id']?.toString() ?? '',
            displayName: p['display_name']?.toString() ?? p['user_id']?.toString() ?? '',
          )),
        ],

        if (pending.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('PENDING (${pending.length})', style: const TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.5)),
          const SizedBox(height: 8),
          ...pending.map((p) => _MemberTile(
            userId: p['user_id']?.toString() ?? '',
            displayName: p['display_name']?.toString() ?? p['user_id']?.toString() ?? '',
            badge: 'Pending',
            badgeColor: const Color(0xFFD97706),
          )),
        ],

        if (participants.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 48),
            child: Center(child: Text('No participants yet', style: TextStyle(color: Colors.grey[500]))),
          ),
      ],
    );
  }
}

// --- Posts Tab ---
class _PostsTab extends ConsumerStatefulWidget {
  final String sessionId;
  final List<Map<String, dynamic>> posts;
  final VoidCallback onRefresh;
  const _PostsTab({required this.sessionId, required this.posts, required this.onRefresh});

  @override
  ConsumerState<_PostsTab> createState() => _PostsTabState();
}

class _PostsTabState extends ConsumerState<_PostsTab> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  bool _submitting = false;

  Future<void> _submitPost() async {
    if (_titleController.text.trim().isEmpty || _bodyController.text.trim().isEmpty) return;
    final auth = ref.read(authProvider);
    if (auth.accessToken == null) return;

    setState(() => _submitting = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.createSessionPost(widget.sessionId, auth.accessToken!, {
        'title': _titleController.text.trim(),
        'body': _bodyController.text.trim(),
      });
      _titleController.clear();
      _bodyController.clear();
      widget.onRefresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // New post form
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFE0E3E5))),
          ),
          child: Column(
            children: [
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(hintText: 'Post title...', border: InputBorder.none),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              TextField(
                controller: _bodyController,
                decoration: const InputDecoration(hintText: 'Write something for the group...', border: InputBorder.none),
                maxLines: 2,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _submitting ? null : _submitPost,
                  child: _submitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Post'),
                ),
              ),
            ],
          ),
        ),

        // Posts list
        Expanded(
          child: widget.posts.isEmpty
              ? Center(child: Text('No posts yet', style: TextStyle(color: Colors.grey[500])))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: widget.posts.length,
                  itemBuilder: (context, index) {
                    final post = widget.posts[index];
                    return _PostCard(post: post);
                  },
                ),
        ),
      ],
    );
  }
}

// --- Reviews Tab ---
class _ReviewsTab extends ConsumerStatefulWidget {
  final String sessionId;
  final List<Map<String, dynamic>> reviews;
  final List<Map<String, dynamic>> participants;
  final VoidCallback onRefresh;
  const _ReviewsTab({required this.sessionId, required this.reviews, required this.participants, required this.onRefresh});

  @override
  ConsumerState<_ReviewsTab> createState() => _ReviewsTabState();
}

class _ReviewsTabState extends ConsumerState<_ReviewsTab> {
  String? _selectedUserId;
  int _rating = 5;
  final _commentController = TextEditingController();
  bool _submitting = false;

  Future<void> _submitReview() async {
    if (_selectedUserId == null) return;
    final auth = ref.read(authProvider);
    if (auth.accessToken == null) return;

    setState(() => _submitting = true);
    try {
      final client = ref.read(apiClientProvider);
      await client.createSessionReview(widget.sessionId, auth.accessToken!, {
        'reviewed_user_id': _selectedUserId,
        'rating': _rating,
        'comment': _commentController.text.trim().isEmpty ? null : _commentController.text.trim(),
      });
      _commentController.clear();
      setState(() { _selectedUserId = null; _rating = 5; });
      widget.onRefresh();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accepted = widget.participants.where((p) => p['join_status']?.toString() == 'accepted').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Review form
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E3E5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Rate a teammate', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedUserId,
                hint: const Text('Select player'),
                isExpanded: true,
                decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                items: accepted.map((p) {
                  final uid = p['user_id']?.toString() ?? '';
                  final name = p['display_name']?.toString() ?? uid;
                  return DropdownMenuItem(value: uid, child: Text(name));
                }).toList(),
                onChanged: (v) => setState(() => _selectedUserId = v),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (int i = 1; i <= 5; i++)
                    GestureDetector(
                      onTap: () => setState(() => _rating = i),
                      child: Icon(
                        i <= _rating ? Icons.star : Icons.star_border,
                        size: 28,
                        color: i <= _rating ? Colors.amber[700] : Colors.grey[400],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _commentController,
                decoration: const InputDecoration(hintText: 'Add a comment (optional)...'),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: (_submitting || _selectedUserId == null) ? null : _submitReview,
                  child: _submitting
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Text('Submit Review'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Reviews list
        if (widget.reviews.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: Center(child: Text('No reviews yet', style: TextStyle(color: Colors.grey[500]))),
          ),
        ...widget.reviews.map((r) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _ReviewCard(review: r),
        )),
      ],
    );
  }
}

// --- Shared widgets ---
class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
      child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF515F74)),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(color: Color(0xFF374151), fontSize: 14))),
      ],
    );
  }
}

class _MemberTile extends StatelessWidget {
  final String userId;
  final String displayName;
  final String? badge;
  final Color? badgeColor;
  final bool isHost;

  const _MemberTile({
    required this.userId,
    required this.displayName,
    this.badge,
    this.badgeColor,
    this.isHost = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: isHost ? const Color(0xFF003EC7).withValues(alpha: 0.3) : const Color(0xFFE0E3E5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: (badgeColor ?? const Color(0xFF003EC7)).withValues(alpha: 0.1),
            child: Text(
              userId.isNotEmpty ? userId[0].toUpperCase() : '?',
              style: TextStyle(color: badgeColor ?? const Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                Text(userId, style: const TextStyle(color: Color(0xFF737688), fontSize: 12)),
              ],
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: (badgeColor ?? const Color(0xFF003EC7)).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(badge!, style: TextStyle(color: badgeColor ?? const Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 11)),
            ),
        ],
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  const _PostCard({required this.post});

  @override
  Widget build(BuildContext context) {
    final title = post['title']?.toString() ?? '';
    final body = post['body']?.toString() ?? '';
    final author = post['author_user_id']?.toString() ?? '';
    final createdAt = post['created_at']?.toString() ?? '';
    final dateStr = createdAt.length >= 10 ? createdAt.substring(0, 10) : '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
                radius: 14,
                backgroundColor: const Color(0xFF003EC7).withValues(alpha: 0.1),
                child: Text(author.isNotEmpty ? author[0].toUpperCase() : '?',
                    style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(author, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
              if (dateStr.isNotEmpty) Text(dateStr, style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
            ],
          ),
          if (title.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          ],
          if (body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(body, style: const TextStyle(color: Color(0xFF374151), height: 1.4)),
          ],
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
    final reviewer = review['reviewer_user_id']?.toString() ?? '';
    final reviewed = review['reviewed_user_id']?.toString() ?? '';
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
                radius: 14,
                backgroundColor: const Color(0xFF003EC7).withValues(alpha: 0.1),
                child: Text(reviewer.isNotEmpty ? reviewer[0].toUpperCase() : '?',
                    style: const TextStyle(color: Color(0xFF003EC7), fontWeight: FontWeight.w700, fontSize: 11)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reviewer, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    Text('reviewed $reviewed', style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
                  ],
                ),
              ),
              if (dateStr.isNotEmpty) Text(dateStr, style: const TextStyle(color: Color(0xFF737688), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (int i = 0; i < 5; i++)
                Icon(i < rating ? Icons.star : Icons.star_border, size: 16, color: i < rating ? Colors.amber[700] : Colors.grey[400]),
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
