import 'package:flutter/material.dart';

class SegmentControl extends StatefulWidget {
  final List<String> segments;
  final void Function(int)? onSegmentTapped;
  final int initialIndex;

  const SegmentControl({
    super.key,
    required this.segments,
    this.onSegmentTapped,
    this.initialIndex = 0,
  });

  @override
  State<SegmentControl> createState() => _SegmentControlState();
}

class _SegmentControlState extends State<SegmentControl> {
  late int selectedIndex;

  @override
  void initState() {
    super.initState();
    selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.segments.length,
                (index) => _buildSegment(index, colorScheme),
          ),
        ),
      ),
    );
  }

  Widget _buildSegment(int index, ColorScheme colorScheme) {
    final isSelected = selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: () {
          setState(() {
            selectedIndex = index;
          });
          widget.onSegmentTapped?.call(index);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: isSelected ? colorScheme.primary : colorScheme
                .surfaceContainerLow,
            border: Border.all(
              color: isSelected ? colorScheme.primary : colorScheme.outline
                  .withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isSelected)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.check,
                    size: 16,
                    color: colorScheme.onPrimary,
                  ),
                ),
              Text(
                widget.segments[index],
                style: TextStyle(
                  color: isSelected ? colorScheme.onPrimary : colorScheme
                      .onSurfaceVariant,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}