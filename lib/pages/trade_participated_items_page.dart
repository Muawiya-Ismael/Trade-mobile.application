import 'package:flutter/material.dart';
import 'package:trade_app/pages/trade_item_details_page.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../controllers/trades_page_controller.dart';
import '../models/item_model.dart';
import '../widgets/dialog/confirmation_dialog.dart';
import '../widgets/trade_card/trade_item_list.dart';

class TradeParticipatedItemsPage extends StatelessWidget {
  final List<TradeItemModel> items;
  final String tradeId;
  final TradePageController tradePageController;
  final num? mortgaged;
  const TradeParticipatedItemsPage({super.key, required this.items, required this.tradeId, required this.tradePageController, this.mortgaged});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Participated Items"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
          child:OrientationBuilder(
              builder: (context, orientation){
                if(orientation == Orientation.landscape){
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // Two items per row
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 1.7,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      return Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Theme.of(context).colorScheme.surfaceContainer,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.max ,
                            children: [
                              TradeItemList(
                                item: item,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ItemDetailsPage(item: item),
                                    ),
                                  );
                                },
                              ),
                              FilledButton(
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (BuildContext context) => ConfirmationDialog(
                                        title: "Confirm Trade Item?",
                                        content: "Are you sure you want to choose this item to trade with?",
                                        actionButtonName: "Yes, Choose",
                                        cancelButtonName: "No, Cancel",
                                        onConfirmed: () => Navigator.pop(context, true),
                                      ),
                                    );

                                    if (confirmed == true) {
                                      try {
                                        await tradePageController.completeTrade(tradeId,);
                                        Navigator.of(context).pop();
                                        SuccessfulConfirmationMassage.show(context, "You have successfully completed the trade with ${item.name}.",);
                                      } catch (e) {
                                        ErrorConfirmationMassage.show(context, "Failed to complete trade: $e",);
                                      }
                                    }
                                  },
                                  child: const Text("Chose this item to trade with")),
                              SizedBox(height: 16),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    return Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: Theme.of(context).colorScheme.surfaceContainer,
                        ),
                        child: Column(
                          children: [
                            TradeItemList(
                              item: item,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ItemDetailsPage(item: item),
                                  ),
                                );
                              },
                            ),
                            FilledButton(
                                onPressed: () async {
                                  final confirmed = await showDialog<bool>(
                                    context: context,
                                    builder: (BuildContext context) => ConfirmationDialog(
                                      title: "Confirm Trade Item?",
                                      content: "Are you sure you want to choose this item to trade with?",
                                      actionButtonName: "Yes, Choose",
                                      cancelButtonName: "No, Cancel",
                                      onConfirmed: () => Navigator.pop(context, true),
                                    ),
                                  );

                                  if (confirmed == true) {
                                    try {
                                      await tradePageController.completeTrade(tradeId,);

                                      Navigator.of(context).pop();
                                      SuccessfulConfirmationMassage.show(context, "You have successfully completed the trade with ${item.name}.",);
                                    } catch (e) {
                                      ErrorConfirmationMassage.show(context, "Failed to complete trade: $e",);
                                    }
                                  }
                                },
                                child: const Text("Chose this item to trade with")),
                            SizedBox(height: 16),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }
          )
      ),
    );
  }
}
