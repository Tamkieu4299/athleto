import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_state.dart';
import '../../widgets/image_picker_widget.dart';

class VenueEditorPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? venue;
  const VenueEditorPage({super.key, this.venue});

  @override
  ConsumerState<VenueEditorPage> createState() => _VenueEditorPageState();
}

class _VenueEditorPageState extends ConsumerState<VenueEditorPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _addressController;
  late final TextEditingController _phoneController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _websiteController;
  bool _saving = false;

  bool get _isEditing => widget.venue != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.venue?['name']?.toString() ?? '');
    _addressController = TextEditingController(text: widget.venue?['address']?.toString() ?? '');
    _phoneController = TextEditingController(text: widget.venue?['contact_phone']?.toString() ?? '');
    _descriptionController = TextEditingController(text: widget.venue?['description']?.toString() ?? '');
    _websiteController = TextEditingController(text: widget.venue?['website']?.toString() ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _descriptionController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final auth = ref.read(authProvider);
    final client = ref.read(apiClientProvider);
    final payload = {
      'name': _nameController.text.trim(),
      'address': _addressController.text.trim(),
      'location': {'lat': 40.7, 'lon': -74.0},
      if (_phoneController.text.trim().isNotEmpty) 'contact_phone': _phoneController.text.trim(),
      if (_descriptionController.text.trim().isNotEmpty) 'description': _descriptionController.text.trim(),
      if (_websiteController.text.trim().isNotEmpty) 'website': _websiteController.text.trim(),
    };

    try {
      if (_isEditing) {
        await client.updateVenue(widget.venue!['id'] as String, auth.accessToken!, payload);
      } else {
        await client.createVenue(auth.accessToken!, payload);
      }
      if (mounted) {
        ref.invalidate(managedVenuesProvider);
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save venue: $e')),
        );
      }
    } finally {
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    if (!auth.isManager) {
      return Scaffold(
        appBar: AppBar(title: Text(_isEditing ? 'Edit Venue' : 'New Venue')),
        body: const Center(child: Text('Access restricted to venue managers.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Venue' : 'New Venue'),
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
                  labelText: 'Venue name',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter venue name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) => v == null || v.trim().isEmpty ? 'Enter address' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Contact phone (optional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.description_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _websiteController,
                decoration: const InputDecoration(
                  labelText: 'Website (optional)',
                  prefixIcon: Icon(Icons.language),
                ),
              ),
              const SizedBox(height: 32),
              if (_isEditing)
                ImagePickerWidget(
                  images: (widget.venue?['images'] as List?)?.map((e) => Map<String, dynamic>.from(e as Map)).toList() ?? [],
                  entityType: 'venue',
                  entityId: widget.venue!['id'] as String,
                ),
              if (_isEditing) const SizedBox(height: 24),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : Text(_isEditing ? 'Update Venue' : 'Create Venue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
