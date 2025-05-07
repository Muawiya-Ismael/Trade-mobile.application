import 'package:flutter/material.dart';
import 'package:trade_app/pages/trade_item_details_page.dart';
import '../models/item_model.dart';
import '../widgets/trade_card/trade_item_list.dart';

class TradeItemsOptionsPage extends StatelessWidget {
  final List<ItemModel> items;

  const TradeItemsOptionsPage({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trade Items Options"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return TradeItemList(
            item: item,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ItemDetailsPage(item: item),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
