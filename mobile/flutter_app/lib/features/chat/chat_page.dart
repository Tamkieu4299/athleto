import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../sessions/session_group_page.dart';

class ChatPage extends ConsumerWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessions = ref.watch(mySessionsProvider).valueOrNull ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(),
        const SizedBox(height: 16),
        const _SearchBox(),
        const SizedBox(height: 16),
        ...sessions.asMap().entries.map(
          (entry) {
            final index = entry.key;
            final session = entry.value;
            final sessionId = session['id']?.toString() ?? 'session_${index + 1}';
            final title = session['title']?.toString() ?? 'Chat';
            final mode = session['approval_mode']?.toString() ?? 'manual_verify';
            final hostName = session['host_name']?.toString() ?? '';
            final participantCount = session['participant_count'] ?? 0;
            return Padding(
              padding: EdgeInsets.only(bottom: index == sessions.length - 1 ? 0 : 12),
              child: _ChatThread(
                sessionId: sessionId,
                name: title,
                meta: hostName.isNotEmpty ? 'Hosted by $hostName · $participantCount players' : mode == 'auto_accept' ? 'Auto-accept' : 'Manual approval',
                preview: 'Session chat and coordination.',
                unread: index == 0,
              ),
            );
          },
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
          'Chat',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Every club, session, and match gets one shared conversation.',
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
                hintText: 'Search chats, groups, or sessions...',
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

class _ChatThread extends StatelessWidget {
  final String sessionId;
  final String name;
  final String meta;
  final String preview;
  final bool unread;

  const _ChatThread({
    required this.sessionId,
    required this.name,
    required this.meta,
    required this.preview,
    required this.unread,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SessionGroupPage(sessionId: sessionId, sessionTitle: name),
          ),
        );
      },
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: unread ? const Color(0xFF003EC7) : const Color(0xFFC3C5D9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(unread ? 0.04 : 0.02),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: unread ? const Color(0xFFE3E8FF) : const Color(0xFFF2F4F6),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.forum, color: Color(0xFF003EC7)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: Color(0xFF003EC7),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(meta, style: const TextStyle(color: Color(0xFF515F74), fontSize: 12)),
                const SizedBox(height: 6),
                Text(
                  preview,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF515F74)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
        ],
      ),
    ),
    );
  }
}
