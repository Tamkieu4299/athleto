import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_client.dart';
import '../../state/app_state.dart';

class CourtPostsPage extends ConsumerStatefulWidget {
  final String courtId;
  final String courtName;
  const CourtPostsPage({super.key, required this.courtId, required this.courtName});

  @override
  ConsumerState<CourtPostsPage> createState() => _CourtPostsPageState();
}

class _CourtPostsPageState extends ConsumerState<CourtPostsPage> {
  List<Map<String, dynamic>> _posts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPosts();
  }

  Future<void> _loadPosts() async {
    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    if (auth.accessToken == null) return;
    setState(() => _loading = true);
    try {
      final posts = await client.listCourtPosts(widget.courtId, auth.accessToken!);
      if (mounted) setState(() { _posts = posts; _loading = false; });
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showCreateDialog() {
    final titleController = TextEditingController();
    final bodyController = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20, right: 20, top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('New Post', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(
                controller: titleController,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Body',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        if (titleController.text.trim().isEmpty || bodyController.text.trim().isEmpty) return;
                        setModalState(() => saving = true);
                        final auth = ref.read(authProvider);
                        final client = ref.read(apiClientProvider);
                        try {
                          await client.createCourtPost(widget.courtId, auth.accessToken!, {
                            'title': titleController.text.trim(),
                            'body': bodyController.text.trim(),
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          _loadPosts();
                        } catch (e) {
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Failed: $e')));
                          }
                        }
                      },
                child: saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Publish'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (!auth.isManager) {
      return Scaffold(
        appBar: AppBar(title: Text('Posts: ${widget.courtName}')),
        body: const Center(child: Text('Access restricted to venue managers.')),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text('Posts: ${widget.courtName}')),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateDialog,
        backgroundColor: const Color(0xFF003EC7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _posts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.article_outlined, size: 64, color: Color(0xFF515F74)),
                      const SizedBox(height: 16),
                      Text('No posts yet', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                      const SizedBox(height: 8),
                      const Text('Create updates for players to see on the court page.'),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadPosts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _posts.length,
                    itemBuilder: (context, index) {
                      final post = _posts[index];
                      return _PostCard(
                        title: post['title']?.toString() ?? '',
                        body: post['body']?.toString() ?? '',
                        date: post['created_at']?.toString()?.substring(0, 10) ?? '',
                      );
                    },
                  ),
                ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final String title;
  final String body;
  final String date;
  const _PostCard({required this.title, required this.body, required this.date});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.article, size: 18, color: Color(0xFF003EC7)),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
            ],
          ),
          const SizedBox(height: 8),
          Text(body, style: const TextStyle(color: Color(0xFF515F74), height: 1.5)),
          if (date.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(date, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
          ],
        ],
      ),
    );
  }
}
