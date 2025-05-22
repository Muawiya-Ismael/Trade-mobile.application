import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ItemImage extends StatelessWidget {
  final List<String> images;
  final double? width;
  final double? height;

  const ItemImage({
    super.key,
    required this.images,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return images.isNotEmpty
        ? ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.network(
        images[0],
        fit: BoxFit.cover,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Icon(Icons.broken_image, size: 64),
          );
        },
      ),
    )
        : const Center(
      child: Icon(Icons.change_history, size: 64),
    );
  }
}