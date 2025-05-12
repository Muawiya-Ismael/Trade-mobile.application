import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../models/item_model.dart';

class ItemSelector extends StatelessWidget {
  final bool isSuggestionMode;
  final List<TradeItemModel> items;
  final TradeItemModel? selectedItem;
  final ValueChanged<TradeItemModel?> onItemSelected;
  final TextEditingController? suggestionController;
  final String? errorText;

  const ItemSelector({
    super.key,
    required this.isSuggestionMode,
    required this.items,
    this.selectedItem,
    required this.onItemSelected,
    this.suggestionController,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return isSuggestionMode
        ? TextFormField(
          controller: suggestionController,
          decoration: InputDecoration(
            labelText: "Item Title",
            errorText: errorText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        )
        : DropdownButtonFormField<TradeItemModel>(
          value: selectedItem,
          isExpanded: true,
          dropdownColor: Theme.of(context).colorScheme.surface,
          decoration: InputDecoration(
            labelText: "Item options",
            errorText: errorText,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          items:
              items.map((item) {
                return DropdownMenuItem(
                  value: item,
                  child: Text(item.name, overflow: TextOverflow.ellipsis),
                );
              }).toList(),
          onChanged: onItemSelected,
        );
  }
}
