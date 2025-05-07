import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/item_model.dart';
import '../trade_item/item_badge.dart';
import '../trade_item/item_image.dart';
import '../trade_item/item_label.dart';

class TradeItem extends StatelessWidget {
  final TradeItemModel item;
  final VoidCallback onTap;
  final int? optionCount;

  const TradeItem({
    super.key,
    required this.item,
    required this.onTap,
    this.optionCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Flexible(
      child: InkWell(
        onTap: onTap,
        child: AspectRatio(
          aspectRatio: 1,
          child: Container(
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceBright,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Main image content
                Positioned.fill(
                  child: ItemImage(images: item.images),
                ),

                // Optional badge
                if (optionCount != null && optionCount! > 1)
                  Positioned(
                    top: 6,
                    right: 6,
                    child: ItemBadge(count: optionCount!),
                  ),

                // Label at bottom
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: ItemLabel(text: item.name),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// loadingBuilder: (context, child, loadingProgress) {
// if (loadingProgress == null) return child;
// return Center(
// child: CircularProgressIndicator(
// value: loadingProgress.expectedTotalBytes != null
// ? loadingProgress.cumulativeBytesLoaded /
// loadingProgress.expectedTotalBytes!
//     : null,
// ),
// );
// },