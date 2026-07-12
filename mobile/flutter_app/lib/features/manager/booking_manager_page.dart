import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../services/api_client.dart';
import '../../state/app_state.dart';

class BookingManagerPage extends ConsumerStatefulWidget {
  final String courtId;
  final String courtName;
  const BookingManagerPage({super.key, required this.courtId, required this.courtName});

  @override
  ConsumerState<BookingManagerPage> createState() => _BookingManagerPageState();
}

class _BookingManagerPageState extends ConsumerState<BookingManagerPage> {
  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _blocks = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    if (auth.accessToken == null) return;
    setState(() { _loading = true; _error = null; });
    try {
      final bookings = await client.getCourtBookings(widget.courtId, auth.accessToken!);
      final blocks = await client.listCourtBlocks(widget.courtId, auth.accessToken!);
      if (mounted) setState(() { _bookings = bookings; _blocks = blocks; _loading = false; });
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _updateStatus(String bookingId, String status) async {
    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    if (auth.accessToken == null) return;
    try {
      await client.updateBookingStatus(bookingId, status, auth.accessToken!);
      _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
      }
    }
  }

  void _showBlockDialog() {
    DateTime? startDate;
    DateTime? endDate;
    TimeOfDay startHour = const TimeOfDay(hour: 8, minute: 0);
    TimeOfDay endHour = const TimeOfDay(hour: 12, minute: 0);
    String reason = 'maintenance';
    final noteController = TextEditingController();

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
              Text('Block Time Slot', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                        if (picked != null) setModalState(() => startDate = picked);
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(startDate != null ? '${startDate!.day}/${startDate!.month}' : 'Start date'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(context: context, initialTime: startHour);
                        if (picked != null) setModalState(() => startHour = picked);
                      },
                      icon: const Icon(Icons.access_time, size: 16),
                      label: Text(startHour.format(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDatePicker(context: context, initialDate: startDate ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 90)));
                        if (picked != null) setModalState(() => endDate = picked);
                      },
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(endDate != null ? '${endDate!.day}/${endDate!.month}' : 'End date'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showTimePicker(context: context, initialTime: endHour);
                        if (picked != null) setModalState(() => endHour = picked);
                      },
                      icon: const Icon(Icons.access_time, size: 16),
                      label: Text(endHour.format(context)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: reason,
                decoration: const InputDecoration(labelText: 'Reason'),
                items: const [
                  DropdownMenuItem(value: 'maintenance', child: Text('Maintenance')),
                  DropdownMenuItem(value: 'renovation', child: Text('Renovation')),
                  DropdownMenuItem(value: 'event', child: Text('Private Event')),
                  DropdownMenuItem(value: 'weather', child: Text('Weather')),
                  DropdownMenuItem(value: 'other', child: Text('Other')),
                ],
                onChanged: (v) => setModalState(() => reason = v!),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: noteController,
                decoration: const InputDecoration(labelText: 'Note (optional)'),
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: (startDate == null || endDate == null)
                    ? null
                    : () async {
                        final auth = ref.read(authProvider);
                        final client = ref.read(apiClientProvider);
                        final startDt = DateTime(startDate!.year, startDate!.month, startDate!.day, startHour.hour, startHour.minute);
                        final endDt = DateTime(endDate!.year, endDate!.month, endDate!.day, endHour.hour, endHour.minute);
                        try {
                          await client.createCourtBlock(widget.courtId, auth.accessToken!, {
                            'start_time': startDt.toIso8601String(),
                            'end_time': endDt.toIso8601String(),
                            'reason': reason,
                            if (noteController.text.trim().isNotEmpty) 'note': noteController.text.trim(),
                          });
                          if (ctx.mounted) Navigator.pop(ctx);
                          _loadData();
                        } catch (e) {
                          if (ctx.mounted) ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Failed: $e')));
                        }
                      },
                child: const Text('Create Block'),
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
        appBar: AppBar(title: Text(widget.courtName)),
        body: const Center(child: Text('Access restricted to venue managers.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.courtName),
        actions: [
          IconButton(icon: const Icon(Icons.block), tooltip: 'Block Slot', onPressed: _showBlockDialog),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
                      const SizedBox(height: 12),
                      Text('Failed to load', style: TextStyle(color: Colors.grey[600])),
                      const SizedBox(height: 8),
                      FilledButton(onPressed: _loadData, child: const Text('Retry')),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Blocked slots
                      if (_blocks.isNotEmpty) ...[
                        Row(
                          children: [
                            const Icon(Icons.block, size: 18, color: Color(0xFFCC3333)),
                            const SizedBox(width: 8),
                            Text('Blocked Slots', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ..._blocks.map((block) => _BlockCard(
                          block: block,
                          onDelete: () async {
                            final auth = ref.read(authProvider);
                            final client = ref.read(apiClientProvider);
                            try {
                              await client.deleteCourtBlock(widget.courtId, block['id'], auth.accessToken!);
                              _loadData();
                            } catch (_) {}
                          },
                        )),
                        const SizedBox(height: 20),
                      ],
                      // Bookings
                      Text(
                        'Bookings',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      if (_bookings.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(
                            child: Text('No bookings yet', style: TextStyle(color: Color(0xFF737688))),
                          ),
                        ),
                      ..._bookings.map((booking) => _BookingManagerCard(
                        booking: booking,
                        onConfirm: () => _updateStatus(booking['id'], 'confirmed'),
                        onCancel: () => _updateStatus(booking['id'], 'cancelled'),
                      )),
                    ],
                  ),
                ),
    );
  }
}

class _BlockCard extends StatelessWidget {
  final Map<String, dynamic> block;
  final VoidCallback onDelete;
  const _BlockCard({required this.block, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3CD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8D9A0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.block, size: 20, color: Color(0xFF856404)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${block['start_time']?.toString()?.substring(0, 16) ?? ''} — ${block['end_time']?.toString()?.substring(0, 16) ?? ''}',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                Text(
                  block['reason']?.toString() ?? '',
                  style: const TextStyle(color: Color(0xFF856404), fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, size: 18),
            color: const Color(0xFFCC3333),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

class _BookingManagerCard extends StatelessWidget {
  final Map<String, dynamic> booking;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;
  const _BookingManagerCard({required this.booking, required this.onConfirm, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final status = booking['status']?.toString() ?? 'pending';
    final isPending = status == 'pending';
    final isCancelled = status == 'cancelled';
    final isConfirmed = status == 'confirmed';

    Color chipColor;
    String chipLabel;
    if (isConfirmed) {
      chipColor = const Color(0xFF005A3C);
      chipLabel = 'Confirmed';
    } else if (isCancelled) {
      chipColor = const Color(0xFFCC3333);
      chipLabel = 'Cancelled';
    } else {
      chipColor = const Color(0xFF003EC7);
      chipLabel = 'Pending';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC3C5D9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.person, color: chipColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'User ${booking['user_id']?.toString() ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      '${booking['start_time']?.toString()?.substring(0, 16) ?? ''} — ${booking['end_time']?.toString()?.substring(11, 16) ?? ''}',
                      style: const TextStyle(color: Color(0xFF515F74), fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(chipLabel, style: TextStyle(color: chipColor, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ],
          ),
          if (isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFCC3333)),
                    child: const Text('Decline'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: onConfirm,
                    child: const Text('Confirm'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
