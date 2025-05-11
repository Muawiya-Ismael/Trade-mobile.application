
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/item_model.dart';
import '../trade_item/item_image.dart';
import '../trade_item/trade_item_content.dart';
import '../trade_items_options_list/trade_items_options_card.dart';

class TradeItemList extends StatelessWidget {
  final TradeItemModel item;
  final VoidCallback onTap;

  const TradeItemList({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: TradeItemsOptionsCard(
        child: Row(
          children: [
            Expanded(
              flex: 1,
              child: AspectRatio(
                aspectRatio: 1,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ItemImage(images: item.images),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: ItemTextContent(
                title: item.name,
                description: item.description,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
