import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../widgets/trade_item_details/image_gallery.dart';
import '../widgets/trade_item_details/item_details_header.dart';
import '../widgets/trade_item_details/main_image_viewer.dart';

class ItemDetailsPage extends StatefulWidget {
  final TradeItemModel item;
  const ItemDetailsPage({super.key, required this.item});

  @override
  State<ItemDetailsPage> createState() => _ItemDetailsPageState();
}

class _ItemDetailsPageState extends State<ItemDetailsPage> {
  int _selectedImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ItemDetailsHeader(
              title: widget.item.name,
              description: widget.item.description,
              onClose: () => Navigator.of(context).pop(),
            ),

            if (widget.item.images.isNotEmpty) ...[
              Expanded(
                child: MainImageViewer(
                  imageUrl: widget.item.images[_selectedImageIndex],
                ),
              ),
              if (widget.item.images.length > 1)
                ImageGallery(
                  images: widget.item.images,
                  selectedIndex: _selectedImageIndex,
                  onImageSelected: (index) {
                    setState(() {
                      _selectedImageIndex = index;
                    });
                  },
                ),
              const SizedBox(height: 8),
            ],
          ],
        ),
      ),
    );
  }
}
