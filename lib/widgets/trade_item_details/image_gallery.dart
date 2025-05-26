import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ImageGallery extends StatelessWidget {
  final List<String> images;
  final int selectedIndex;
  final ValueChanged<int> onImageSelected;

  const ImageGallery({
    super.key,
    required this.images,
    required this.selectedIndex,
    required this.onImageSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 100,
      child: images.length < 4
          ? _buildCenteredThumbnails(theme)
          : _buildScrollableThumbnails(theme),
    );
  }

  Widget _buildCenteredThumbnails(ThemeData theme) {
    return Center(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (int index = 0; index < images.length; index++)
            Padding(
              padding: EdgeInsets.only(
                right: index < images.length - 1 ? 12 : 0,
              ),
              child: _buildThumbnail(theme, index),
            ),
        ],
      ),
    );
  }

  Widget _buildScrollableThumbnails(ThemeData theme) {
    return ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: images.length,
      separatorBuilder: (_, __) => const SizedBox(width: 12),
      itemBuilder: (context, index) => _buildThumbnail(theme, index),
    );
  }

  Widget _buildThumbnail(ThemeData theme, int index) {
    return GestureDetector(
      onTap: () => onImageSelected(index),
      child: Container(
        width: 80,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selectedIndex == index
                ? theme.colorScheme.primary
                : Colors.transparent,
            width: 3,
          ),
          color: theme.colorScheme.surfaceBright,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            images[index],
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Center(
                child: Icon(
                  Icons.broken_image,
                  color: theme.colorScheme.error,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}