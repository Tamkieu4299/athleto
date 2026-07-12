import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../classes/class_page.dart';
import '../../state/app_state.dart';

class WorkspacePage extends ConsumerWidget {
  const WorkspacePage({super.key});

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
                Text('Workspaces are for coaches and venue managers.', style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      );
    }
    final workspaces = ref.watch(workspacesProvider).valueOrNull ?? [];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Header(),
        const SizedBox(height: 16),
        ...workspaces.map(
          (workspace) {
            final type = workspace['workspace_type']?.toString() ?? 'workspace';
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _WorkspaceTile(
                title: workspace['name']?.toString() ?? 'Workspace',
                meta: type == 'coach'
                    ? 'Publish classes and manage training flow'
                    : type == 'venue'
                        ? 'Approve bookings and manage court inventory'
                        : 'Reuse sessions, chat, and reviews from the core model',
                icon: type == 'coach'
                    ? Icons.school
                    : type == 'venue'
                        ? Icons.event_available
                        : Icons.groups,
                accent: type == 'coach'
                    ? const Color(0xFF003EC7)
                    : type == 'venue'
                        ? const Color(0xFF005A3C)
                        : const Color(0xFF0D1C2F),
                route: type == 'coach' ? const ClassPage() : null,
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
          'Workspace',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: const Color(0xFF003EC7),
                fontWeight: FontWeight.w800,
              ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Switch between reusable spaces for coaching, venues, clubs, and shared sessions.',
          style: TextStyle(color: Color(0xFF515F74), height: 1.4),
        ),
      ],
    );
  }
}

class _WorkspaceTile extends StatelessWidget {
  final String title;
  final String meta;
  final IconData icon;
  final Color accent;
  final Widget? route;

  const _WorkspaceTile({
    required this.title,
    required this.meta,
    required this.icon,
    required this.accent,
    this.route,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: route == null
          ? null
          : () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => route!),
              );
            },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFC3C5D9)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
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
            const Icon(Icons.chevron_right, color: Color(0xFF003EC7)),
          ],
        ),
      ),
    );
  }
}
