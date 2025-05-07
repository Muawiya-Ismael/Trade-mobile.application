import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../widgets/trade_item_details/image_gallery.dart';
import '../widgets/trade_item_details/item_details_header.dart';
import '../widgets/trade_item_details/main_image_viewer.dart';

class ItemDetailsPage extends StatefulWidget {
  final ItemModel item;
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


//
// class ItemDetailsPage extends StatefulWidget {
//   final ItemModel item;
//   const ItemDetailsPage({super.key, required this.item});
//
//   @override
//   State<ItemDetailsPage> createState() => _ItemDetailsPageState();
// }
//
// class _ItemDetailsPageState extends State<ItemDetailsPage> {
//   int _selectedImageIndex = 0;
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final screenWidth = MediaQuery.of(context).size.width;
//
//     return Scaffold(
//       backgroundColor: theme.colorScheme.surface,
//       body: SafeArea(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       widget.item.name,
//                       style: theme.textTheme.headlineMedium?.copyWith(
//                         fontWeight: FontWeight.bold,
//                         color: theme.colorScheme.primary,
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ),
//                   IconButton(
//                     icon: Icon(
//                       Icons.close,
//                       size: 28,
//                       color: theme.colorScheme.onSurface,
//                     ),
//                     onPressed: () => Navigator.of(context).pop(),
//                   )
//                 ],
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 16),
//               child: Text(
//                 widget.item.description,
//                 style: theme.textTheme.bodyLarge?.copyWith(
//                   color: theme.colorScheme.secondary,
//                 ),
//               ),
//             ),
//             if (widget.item.images.isNotEmpty)
//               Expanded(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 16),
//                   child: Center(
//                     child: Container(
//                       width: screenWidth,
//                       margin: const EdgeInsets.symmetric(horizontal: 16),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(20),
//                         color: theme.colorScheme.surfaceBright,
//                       ),
//                       child: ClipRRect(
//                         borderRadius: BorderRadius.circular(20),
//                         child: Image.asset(
//                           widget.item.images[_selectedImageIndex],
//                           fit: BoxFit.contain,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Center(
//                               child: Column(
//                                 mainAxisAlignment: MainAxisAlignment.center,
//                                 children: [
//                                   Icon(
//                                     Icons.broken_image,
//                                     size: 60,
//                                     color: theme.colorScheme.error,
//                                   ),
//                                   const SizedBox(height: 8),
//                                   Text(
//                                     'Failed to load image',
//                                     style: theme.textTheme.bodyMedium?.copyWith(
//                                       color: theme.colorScheme.error,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//
//             if (widget.item.images.length > 1)
//               SizedBox(
//                 height: 100,
//                 child: widget.item.images.length < 4
//                     ? Center(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       for (int index = 0; index < widget.item.images.length; index++)
//                         Padding(
//                           padding: EdgeInsets.only(
//                             right: index < widget.item.images.length - 1 ? 12 : 0,
//                           ),
//                           child: GestureDetector(
//                             onTap: () {
//                               setState(() {
//                                 _selectedImageIndex = index;
//                               });
//                             },
//                             child: Container(
//                               width: 80,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 border: Border.all(
//                                   color: _selectedImageIndex == index
//                                       ? theme.colorScheme.primary
//                                       : Colors.transparent,
//                                   width: 3,
//                                 ),
//                                 color: theme.colorScheme.surfaceBright,
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(10),
//                                 child: Image.asset(
//                                   widget.item.images[index],
//                                   fit: BoxFit.cover,
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return Center(
//                                       child: Icon(
//                                         Icons.broken_image,
//                                         color: theme.colorScheme.error,
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                     ],
//                   ),
//                 )
//                     : ListView.separated(
//                   scrollDirection: Axis.horizontal,
//                   padding: const EdgeInsets.symmetric(horizontal: 16),
//                   itemCount: widget.item.images.length,
//                   separatorBuilder: (_, __) => const SizedBox(width: 12),
//                   itemBuilder: (context, index) {
//                     return GestureDetector(
//                       onTap: () {
//                         setState(() {
//                           _selectedImageIndex = index;
//                         });
//                       },
//                       child: Container(
//                         width: 80,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: _selectedImageIndex == index
//                                 ? theme.colorScheme.primary
//                                 : Colors.transparent,
//                             width: 3,
//                           ),
//                           color: theme.colorScheme.surfaceBright,
//                         ),
//                         child: ClipRRect(
//                           borderRadius: BorderRadius.circular(10),
//                           child: Image.asset(
//                             widget.item.images[index],
//                             fit: BoxFit.cover,
//                             errorBuilder: (context, error, stackTrace) {
//                               return Center(
//                                 child: Icon(
//                                   Icons.broken_image,
//                                   color: theme.colorScheme.error,
//                                 ),
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               ),
//             const SizedBox(height: 8),
//           ],
//         ),
//       ),
//     );
//   }
// }