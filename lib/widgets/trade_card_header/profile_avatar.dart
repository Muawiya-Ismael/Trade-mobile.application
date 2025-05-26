import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ProfileAvatar extends StatelessWidget {
  final String? imagePath;
  final double size;

  const ProfileAvatar({
    super.key,
    this.imagePath,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipOval(
      child: imagePath?.isNotEmpty ?? false
          ? Image.asset(
        imagePath!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackAvatar(theme, size),
      )
          : _buildFallbackAvatar(theme, size),
    );
  }

  Widget _buildFallbackAvatar(ThemeData theme, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: theme.colorScheme.surfaceBright,
      ),
      child: Icon(Icons.person, size: size * 0.6),
    );
  }
}