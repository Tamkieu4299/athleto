import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../state/app_state.dart';

class ImagePickerWidget extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>> images;
  final String entityType;
  final String entityId;
  final bool editable;
  const ImagePickerWidget({
    super.key,
    required this.images,
    required this.entityType,
    required this.entityId,
    this.editable = true,
  });

  @override
  ConsumerState<ImagePickerWidget> createState() => _ImagePickerWidgetState();
}

class _ImagePickerWidgetState extends ConsumerState<ImagePickerWidget> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;

    setState(() => _uploading = true);
    try {
      final auth = ref.read(authProvider);
      final client = ref.read(apiClientProvider);
      if (auth.accessToken == null) return;

      for (final file in picked) {
        final result = await client.uploadFile(auth.accessToken!, file.path);
        final payload = {
          'asset_id': result['asset_id'],
          'url': result['url'],
          'alt': '',
          'sort_order': widget.images.length,
        };
        if (widget.entityType == 'venue') {
          await client.addVenueImage(widget.entityId, auth.accessToken!, payload);
        } else {
          await client.addCourtImage(widget.entityId, auth.accessToken!, payload);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${picked.length} image(s) uploaded')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _removeImage(String assetId) async {
    try {
      final auth = ref.read(authProvider);
      final client = ref.read(apiClientProvider);
      if (auth.accessToken == null) return;

      if (widget.entityType == 'venue') {
        await client.deleteVenueImage(widget.entityId, assetId, auth.accessToken!);
      } else {
        await client.deleteCourtImage(widget.entityId, assetId, auth.accessToken!);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Image removed')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to remove: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Photos',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const Spacer(),
            if (widget.editable)
              _uploading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : TextButton.icon(
                      onPressed: _pickAndUpload,
                      icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                      label: const Text('Add'),
                    ),
          ],
        ),
        const SizedBox(height: 8),
        if (images.isEmpty)
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F4F6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE0E3E5), style: BorderStyle.solid),
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.photo_library_outlined, size: 32, color: Colors.grey[400]),
                  const SizedBox(height: 8),
                  Text('No photos yet', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
                ],
              ),
            ),
          )
        else
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final img = images[index];
                final url = img['url']?.toString() ?? '';
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: url.startsWith('http')
                          ? CachedNetworkImage(
                              imageUrl: url,
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              placeholder: (_, __) => Container(
                                width: 120,
                                height: 120,
                                color: const Color(0xFFF2F4F6),
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              ),
                              errorWidget: (_, __, ___) => Container(
                                width: 120,
                                height: 120,
                                color: const Color(0xFFF2F4F6),
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              ),
                            )
                          : Image.file(
                              File(url),
                              width: 120,
                              height: 120,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 120,
                                height: 120,
                                color: const Color(0xFFF2F4F6),
                                child: const Icon(Icons.broken_image, color: Colors.grey),
                              ),
                            ),
                    ),
                    if (widget.editable)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () {
                            final assetId = img['asset_id']?.toString();
                            if (assetId != null) _removeImage(assetId);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
      ],
    );
  }
}
