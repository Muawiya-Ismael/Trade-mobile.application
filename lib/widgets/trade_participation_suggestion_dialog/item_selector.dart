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
    required this.selectedItem,
    required this.onItemSelected,
    this.suggestionController,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isSuggestionMode)
          TextFormField(
            controller: suggestionController,
            decoration: InputDecoration(
              labelText: "Item Title",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.all(12),
              errorText: errorText,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter an item title';
              }
              return null;
            },
          )
        else
          DropdownButtonFormField<TradeItemModel>(
            value: selectedItem,
            items: items.map((item) {
              return DropdownMenuItem<TradeItemModel>(
                value: item,
                child: Text(item.name),
              );
            }).toList(),
            onChanged: onItemSelected,
            decoration: InputDecoration(
              labelText: "Select Item",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.all(12),
              errorText: errorText,
            ),
            validator: (value) {
              if (value == null) {
                return 'Please select an item';
              }
              return null;
            },
          ),
        if (errorText != null && !isSuggestionMode)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
      ],
    );
  }
}