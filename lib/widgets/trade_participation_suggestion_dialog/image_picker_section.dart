import 'package:flutter/material.dart';
import 'dart:io';

import 'image_thumbnails.dart';
class ImagePickerSection extends StatelessWidget {
  final List<File> selectedImages;
  final VoidCallback onPickImages;
  final ValueChanged<int> onRemoveImage;
  final VoidCallback onClearAll;
  final String? errorText;

  const ImagePickerSection({
    super.key,
    required this.selectedImages,
    required this.onPickImages,
    required this.onRemoveImage,
    required this.onClearAll,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        FilledButton.icon(
          onPressed: onPickImages,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: const Text("Select Images"),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(Icons.info_outline, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            const Flexible(
              child: Text(
                "First image selected will be the main image",
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText!,
            style: TextStyle(
              color: theme.colorScheme.error,
              fontSize: 12,
            ),
          ),
        ],
        if (selectedImages.isNotEmpty) ...[
          const SizedBox(height: 16),
          ImageThumbnails(
            images: selectedImages,
            onRemove: onRemoveImage,
            onClearAll: onClearAll,
          ),
        ],
      ],
    );
  }
}
