import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/login_dialog.dart';
import '../../state/app_state.dart';
import '../notifications/notifications_page.dart';

class HostPage extends ConsumerStatefulWidget {
  const HostPage({super.key});

  @override
  ConsumerState<HostPage> createState() => _HostPageState();
}

class _HostPageState extends ConsumerState<HostPage> {
  bool _submitting = false;

  Future<void> _createMatch() async {
    if (_submitting) return;

    setState(() => _submitting = true);

    try {
      final auth = ref.read(authProvider);
      final apiClient = ref.read(apiClientProvider);
      final token = auth.accessToken;

      if (token == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please sign in first')),
        );
        Navigator.of(context).maybePop();
        return;
      }

      await apiClient.createSession(token, {
        'workspace_type': 'match',
        'context_id': null,
        'title': 'Elite 5v5 Soccer Showdown',
        'sport_type': 'Soccer',
        'skill_level': 'Competitive',
        'location': {
          'name': 'Metropolitan Arena, Field 4',
          'address': 'Metropolitan Arena, Field 4',
          'lat': 40.6782,
          'lon': -73.9442,
        },
        'starts_at': DateTime.now().add(const Duration(days: 1)).toUtc().toIso8601String(),
        'ends_at': DateTime.now().add(const Duration(days: 1, hours: 2)).toUtc().toIso8601String(),
        'capacity': 10,
        'approval_mode': 'auto_accept',
      });

      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(sessionsProvider);
      ref.invalidate(courtsProvider);
      ref.invalidate(workspacesProvider);
      ref.invalidate(bookingsProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Match created and dashboard refreshed')),
      );
      Navigator.of(context).maybePop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not create match: $error')),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (!auth.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showLoginRequiredDialog(context);
        Navigator.of(context).maybePop();
      });
      return const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9FB),
      appBar: AppBar(
        title: const Text('Host a Match'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsPage()),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Host a New Match',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: const Color(0xFF003EC7),
                  ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Fill in the details to rally your community and start the competition.',
              style: TextStyle(color: Color(0xFF515F74), height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFC3C5D9)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Sport',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: const Color(0xFF515F74),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.4,
                        ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 1.1,
                    children: const [
                      _SportOption(label: 'Soccer', icon: Icons.sports_soccer, selected: true),
                      _SportOption(label: 'Hoops', icon: Icons.sports_basketball),
                      _SportOption(label: 'Tennis', icon: Icons.sports_tennis),
                      _SportOption(label: 'Gym', icon: Icons.fitness_center),
                      _SportOption(label: 'Other', icon: Icons.more_horiz),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const _FormLabel('Location'),
                  const SizedBox(height: 8),
                  const TextField(
                    decoration: InputDecoration(
                      hintText: 'Search sports centers...',
                      prefixIcon: Icon(Icons.location_on_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(child: _DropdownField(label: 'Skill Level', value: 'All Levels')),
                      SizedBox(width: 12),
                      Expanded(child: _DropdownField(label: 'Attendees', value: '10 max')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Expanded(child: _DateTimeField(label: 'Date', value: 'Tomorrow', icon: Icons.calendar_month)),
                      SizedBox(width: 12),
                      Expanded(child: _DateTimeField(label: 'Time', value: '07:00 PM', icon: Icons.schedule)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F9FB),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5E9F2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3E8FF),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Icon(Icons.verified_user, color: Color(0xFF003EC7)),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Auto-Accept Attendees',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Players can join instantly without your approval.',
                                style: TextStyle(color: Color(0xFF515F74), height: 1.35),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: true,
                          onChanged: (_) {},
                          activeColor: const Color(0xFF003EC7),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _submitting ? null : _createMatch,
                      child: Text(
                        _submitting ? 'Creating...' : 'Create Match',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Live Preview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF515F74),
                  ),
            ),
            const SizedBox(height: 10),
            const _PreviewCard(
              title: 'Elite 5v5 Soccer Showdown',
              location: 'Metropolitan Arena, Field 4',
              date: 'Tomorrow',
              time: '07:00 PM',
              slotsText: '2/10',
              progress: 0.6,
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF8F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFB9E9D4)),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb, color: Color(0xFF005A3C)),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hosting Tip',
                          style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF005A3C)),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Choose weekday evenings or weekend mornings to fill your match slots faster.',
                          style: TextStyle(color: Color(0xFF515F74), height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SportOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;

  const _SportOption({
    required this.label,
    required this.icon,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final borderColor = selected ? const Color(0xFF003EC7) : const Color(0xFFC3C5D9);
    final background = selected ? const Color(0xFFE3E8FF) : const Color(0xFFF7F9FB);
    final textColor = selected ? const Color(0xFF003EC7) : const Color(0xFF515F74);

    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: selected ? 1.8 : 1),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: textColor),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _FormLabel extends StatelessWidget {
  final String label;
  const _FormLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: Color(0xFF515F74),
        fontWeight: FontWeight.w700,
        fontSize: 12,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  const _DropdownField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E3E5)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              const Icon(Icons.keyboard_arrow_down, color: Color(0xFF737688)),
            ],
          ),
        ),
      ],
    );
  }
}

class _DateTimeField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _DateTimeField({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FormLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFFF7F9FB),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE0E3E5)),
          ),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF003EC7), size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PreviewCard extends StatelessWidget {
  final String title;
  final String location;
  final String date;
  final String time;
  final String slotsText;
  final double progress;

  const _PreviewCard({
    required this.title,
    required this.location,
    required this.date,
    required this.time,
    required this.slotsText,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFC3C5D9)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 180,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF003EC7), Color(0xFF0052FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  left: 16,
                  top: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF005A3C),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Competitive',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  right: 16,
                  bottom: 16,
                  child: _AvatarStack(),
                ),
                const Center(
                  child: CircleAvatar(
                    radius: 32,
                    backgroundColor: Color(0x33FFFFFF),
                    child: Icon(Icons.play_arrow, color: Colors.white, size: 36),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 16, color: Color(0xFF737688)),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(color: Color(0xFF515F74)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _InfoBlock(
                        label: 'Date',
                        value: date,
                        icon: Icons.calendar_month,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _InfoBlock(
                        label: 'Time',
                        value: time,
                        icon: Icons.schedule,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Slots Left',
                            style: TextStyle(
                              color: Color(0xFF737688),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 10,
                              backgroundColor: const Color(0xFFE3E8FF),
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF003EC7)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      slotsText,
                      style: const TextStyle(
                        color: Color(0xFF003EC7),
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {},
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF003EC7),
                    ),
                    child: const Text('Join Match'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _InfoBlock({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FB),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F2)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF003EC7)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label.toUpperCase(),
                  style: const TextStyle(
                    color: Color(0xFF737688),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AvatarStack extends StatelessWidget {
  const _AvatarStack();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MiniAvatar(child: null),
        Transform.translate(
          offset: const Offset(-6, 0),
          child: _MiniAvatar(child: null),
        ),
        Transform.translate(
          offset: const Offset(-12, 0),
          child: _MiniAvatar(
            child: const Text(
              '+8',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Color(0xFF003EC7),
              ),
            ),
            backgroundColor: const Color(0xFFE3E8FF),
          ),
        ),
      ],
    );
  }
}

class _MiniAvatar extends StatelessWidget {
  final Widget? child;
  final Color backgroundColor;

  const _MiniAvatar({
    this.child,
    this.backgroundColor = const Color(0xFFE0E3E5),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Center(child: child),
    );
  }
}
