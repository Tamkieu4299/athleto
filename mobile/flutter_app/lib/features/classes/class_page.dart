import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class ClassPage extends ConsumerWidget {
  const ClassPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    if (!auth.isManager && !auth.isCoach) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(),
          const SizedBox(height: 32),
          Center(
            child: Column(
              children: [
                const Icon(Icons.lock_outline, size: 48, color: Color(0xFF515F74)),
                const SizedBox(height: 12),
                Text('Classes are for coaches and venue managers.', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      );
    }
    final classes = ref.watch(classesProvider).valueOrNull ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(),
        const SizedBox(height: 16),
        ...classes.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ClassCard(
              title: item['title']?.toString() ?? 'Class',
              meta: '${item['sport_type']?.toString() ?? ''} · ${item['skill_level']?.toString() ?? ''} · ${item['status']?.toString() ?? ''}',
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
          'Classes',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Publish reusable training classes inside a coach workspace without rebuilding your profile flow.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }
}

class _ClassCard extends StatelessWidget {
  final String title;
  final String meta;
  const _ClassCard({required this.title, required this.meta});

  @override
  Widget build(BuildContext context) {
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
              color: const Color(0xFF003EC7),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.school, color: Colors.white),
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
