import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';

class CourtBookPage extends ConsumerStatefulWidget {
  final String courtId;
  final String courtName;
  const CourtBookPage({super.key, required this.courtId, required this.courtName});

  @override
  ConsumerState<CourtBookPage> createState() => _CourtBookPageState();
}

class _CourtBookPageState extends ConsumerState<CourtBookPage> {
  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _slots = [];
  String? _selectedSlot;
  bool _loading = true;
  bool _booking = false;
  String? _error;
  String? _successMessage;

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  String _dateStr(DateTime dt) => '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

  Future<void> _loadAvailability() async {
    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    if (auth.accessToken == null) return;

    setState(() {
      _loading = true;
      _error = null;
      _selectedSlot = null;
    });

    try {
      final result = await client.getCourtAvailability(widget.courtId, _dateStr(_selectedDate), auth.accessToken!);
      final slots = (result['slots'] as List?)?.map((s) => Map<String, dynamic>.from(s)).toList() ?? [];
      if (mounted) {
        setState(() {
          _slots = slots;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  void _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
      _loadAvailability();
    }
  }

  Future<void> _bookSlot() async {
    if (_selectedSlot == null) return;
    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    if (auth.accessToken == null) return;

    final slot = _slots.firstWhere((s) => s['start'] == _selectedSlot);
    final startTime = '${_dateStr(_selectedDate)}T${slot['start']}:00';
    final endTime = '${_dateStr(_selectedDate)}T${slot['end']}:00';

    setState(() => _booking = true);
    try {
      await client.createBooking(auth.accessToken!, {
        'court_id': widget.courtId,
        'start_time': startTime,
        'end_time': endTime,
      });
      if (mounted) {
        setState(() {
          _successMessage = 'Booking request submitted!';
          _selectedSlot = null;
        });
        _loadAvailability();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _booking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dayLabel = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][_selectedDate.weekday - 1];

    return Scaffold(
      appBar: AppBar(title: Text('Book ${widget.courtName}')),
      body: Column(
        children: [
          // Date picker
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: Colors.white,
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _selectedDate.isAfter(DateTime.now())
                      ? () {
                          setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
                          _loadAvailability();
                        }
                      : null,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF2F4F6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF003EC7))),
                          Text(
                            '${_selectedDate.day} ${_monthName(_selectedDate.month)}',
                            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() => _selectedDate = _selectedDate.add(const Duration(days: 1)));
                    _loadAvailability();
                  },
                ),
              ],
            ),
          ),
          // Success message
          if (_successMessage != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              color: const Color(0xFFEAF8F2),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: Color(0xFF005A3C), size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(_successMessage!, style: const TextStyle(color: Color(0xFF005A3C), fontWeight: FontWeight.w600))),
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    onPressed: () => setState(() => _successMessage = null),
                  ),
                ],
              ),
            ),
          // Slots
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, size: 48, color: Color(0xFF515F74)),
                            const SizedBox(height: 12),
                            Text('Failed to load availability', style: TextStyle(color: Colors.grey[600])),
                            const SizedBox(height: 8),
                            FilledButton(onPressed: _loadAvailability, child: const Text('Retry')),
                          ],
                        ),
                      )
                    : _slots.isEmpty
                        ? const Center(
                            child: Text('No slots available', style: TextStyle(color: Color(0xFF737688))),
                          )
                        : GridView.builder(
                            padding: const EdgeInsets.all(16),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                              childAspectRatio: 2,
                            ),
                            itemCount: _slots.length,
                            itemBuilder: (context, index) {
                              final slot = _slots[index];
                              final status = slot['status']?.toString() ?? 'available';
                              final isSelected = _selectedSlot == slot['start'];
                              final isAvailable = status == 'available';
                              final isBlocked = status == 'blocked';
                              final isBooked = status == 'booked';

                              Color bgColor;
                              Color textColor;
                              Color borderColor;
                              if (isSelected) {
                                bgColor = const Color(0xFF003EC7);
                                textColor = Colors.white;
                                borderColor = const Color(0xFF003EC7);
                              } else if (isAvailable) {
                                bgColor = const Color(0xFFEAF8F2);
                                textColor = const Color(0xFF005A3C);
                                borderColor = const Color(0xFFB7E4C7);
                              } else if (isBooked) {
                                bgColor = const Color(0xFFF2F4F6);
                                textColor = const Color(0xFF737688);
                                borderColor = const Color(0xFFE0E3E5);
                              } else {
                                bgColor = const Color(0xFFFEF3CD);
                                textColor = const Color(0xFF856404);
                                borderColor = const Color(0xFFE8D9A0);
                              }

                              return GestureDetector(
                                onTap: isAvailable || isSelected
                                    ? () => setState(() => _selectedSlot = isSelected ? null : slot['start'])
                                    : null,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: bgColor,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${slot['start']}-${slot['end']}',
                                        style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                      if (isBooked)
                                        Text('Booked', style: TextStyle(color: textColor, fontSize: 10)),
                                      if (isBlocked)
                                        Text(slot['reason']?.toString() ?? 'Blocked', style: TextStyle(color: textColor, fontSize: 10)),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
      bottomNavigationBar: _selectedSlot != null
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton(
                  onPressed: _booking ? null : _bookSlot,
                  style: FilledButton.styleFrom(minimumSize: const Size(double.infinity, 52)),
                  child: _booking
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text('Confirm Booking: $_selectedSlot', style: const TextStyle(fontSize: 16)),
                ),
              ),
            )
          : null,
    );
  }

  String _monthName(int month) {
    const names = ['', 'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return names[month];
  }
}
