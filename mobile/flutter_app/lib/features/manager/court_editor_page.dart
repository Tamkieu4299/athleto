import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../../widgets/image_picker_widget.dart';

class CourtEditorPage extends ConsumerStatefulWidget {
  final String venueId;
  final Map<String, dynamic>? court;
  const CourtEditorPage({super.key, required this.venueId, this.court});

  @override
  ConsumerState<CourtEditorPage> createState() => _CourtEditorPageState();
}

class _CourtEditorPageState extends ConsumerState<CourtEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _phoneController;
  String _sportType = 'Tennis';
  String _surfaceType = 'Hard';
  String _skillLevel = 'All levels';
  int _slotMinutes = 60;
  Map<String, dynamic> _openingHours = {};
  bool _saving = false;

  bool get _isEditing => widget.court != null;

  static const _sportTypes = ['Tennis', 'Basketball', 'Football', 'Badminton', 'Squash', 'Pickleball', 'Volleyball', 'Multi-sport'];
  static const _surfaceTypes = ['Hard', 'Clay', 'Grass', 'Synthetic', 'Indoor', 'Turf', 'Sand'];
  static const _skillLevels = ['All levels', 'Beginner', 'Intermediate', 'Advanced', 'Competitive'];
  static const _dayNames = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];
  static const _dayLabels = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.court?['name']?.toString() ?? '');
    _priceController = TextEditingController(text: widget.court?['price_per_hour']?.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.court?['description']?.toString() ?? '');
    _phoneController = TextEditingController(text: widget.court?['phone']?.toString() ?? '');
    _sportType = widget.court?['sport_type']?.toString() ?? 'Tennis';
    _surfaceType = widget.court?['surface_type']?.toString() ?? 'Hard';
    _skillLevel = widget.court?['skill_level']?.toString() ?? 'All levels';
    _slotMinutes = widget.court?['booking_slot_minutes'] as int? ?? 60;
    _openingHours = Map<String, dynamic>.from(widget.court?['opening_hours'] as Map? ?? {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    final price = double.tryParse(_priceController.text.trim());
    final payload = <String, dynamic>{
      'venue_id': widget.venueId,
      'name': _nameController.text.trim(),
      'sport_type': _sportType,
      'surface_type': _surfaceType,
      'skill_level': _skillLevel,
      'location': widget.court?['location'] ?? {'lat': 40.7, 'lon': -74.0},
      'opening_hours': _openingHours,
      'booking_slot_minutes': _slotMinutes,
      if (price != null) 'price_per_hour': price,
      if (_descriptionController.text.trim().isNotEmpty) 'description': _descriptionController.text.trim(),
      if (_phoneController.text.trim().isNotEmpty) 'phone': _phoneController.text.trim(),
    };

    try {
      if (_isEditing) {
        payload.remove('venue_id');
        await client.updateCourt(widget.court!['id'] as String, auth.accessToken!, payload);
      } else {
        await client.createCourt(auth.accessToken!, payload);
      }
      if (mounted) {
        ref.invalidate(managedVenuesProvider);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save court: $e')),
        );
      }
    } finally {
      setState(() => _saving = false);
    }
  }

  void _toggleDayClosed(String dayKey) {
    setState(() {
      final existing = _openingHours[dayKey];
      if (existing == null || (existing is Map && existing['closed'] == true)) {
        _openingHours[dayKey] = {'open': '08:00', 'close': '22:00'};
      } else {
        _openingHours[dayKey] = {'closed': true};
      }
    });
  }

  void _updateDayTime(String dayKey, String field, String value) {
    setState(() {
      final existing = _openingHours[dayKey] as Map<String, dynamic>? ?? {};
      _openingHours[dayKey] = {...existing, field: value};
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (!auth.isManager) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit Court' : 'New Court')),
        body: const Center(child: Text('Access restricted to venue managers.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Court' : 'New Court'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Court name',
                  prefixIcon: Icon(Icons.sports_tennis),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter court name' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _sportType,
                decoration: const InputDecoration(
                  labelText: 'Sport type',
                  prefixIcon: Icon(Icons.sports_outlined),
                ),
                items: _sportTypes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _sportType = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _surfaceType,
                decoration: const InputDecoration(
                  labelText: 'Surface type',
                  prefixIcon: Icon(Icons.grid_view),
                ),
                items: _surfaceTypes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _surfaceType = v!),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _skillLevel,
                decoration: const InputDecoration(
                  labelText: 'Skill level',
                  prefixIcon: Icon(Icons.signal_cellular_alt),
                ),
                items: _skillLevels.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _skillLevel = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Price per hour',
                  prefixIcon: Icon(Icons.attach_money),
                  prefixText: '\$ ',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int>(
                value: _slotMinutes,
                decoration: const InputDecoration(
                  labelText: 'Booking slot (minutes)',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                items: [30, 60, 90, 120].map((m) => DropdownMenuItem(value: m, child: Text('$m min'))).toList(),
                onChanged: (v) => setState(() => _slotMinutes = v!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              Text('Opening Hours', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              ...List.generate(7, (i) {
                final dayKey = _dayNames[i];
                final dayData = _openingHours[dayKey];
                final isClosed = dayData == null || (dayData is Map && dayData['closed'] == true);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        child: Text(_dayLabels[i], style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                      Switch(
                        value: !isClosed,
                        onChanged: (_) => _toggleDayClosed(dayKey),
                      ),
                      if (!isClosed) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final parts = (dayData['open'] ?? '08:00').split(':');
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
                              );
                              if (picked != null) {
                                _updateDayTime(dayKey, 'open', '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F4F6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(dayData?['open'] ?? '08:00', textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                        const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('-')),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final parts = (dayData['close'] ?? '22:00').split(':');
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1])),
                              );
                              if (picked != null) {
                                _updateDayTime(dayKey, 'close', '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}');
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F4F6),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(dayData?['close'] ?? '22:00', textAlign: TextAlign.center),
                            ),
                          ),
                        ),
                      ] else
                        const Padding(
                          padding: EdgeInsets.only(left: 8),
                          child: Text('Closed', style: TextStyle(color: Color(0xFF737688))),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 32),
              if (_isEditing)
                ImagePickerWidget(
                  images: (widget.court?['images'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
                  entityType: 'court',
                  entityId: widget.court!['id'] as String,
                ),
              if (_isEditing) const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEditing ? 'Update Court' : 'Create Court'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
