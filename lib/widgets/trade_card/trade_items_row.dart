
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trade_app/widgets/trade_card/trade_item.dart';

import '../../controllers/trades_page_controller.dart';
import '../../models/item_model.dart';
import '../../pages/trade_item_details_page.dart';
import '../../pages/trade_items_options_page.dart';
import '../../pages/trade_participated_items_page.dart';

class TradeItemsRow extends StatelessWidget {
  final bool isCreatedByCurrentUser;
  final TradeItemModel mainItem;
  final List<TradeItemModel> optionItems;
  final List<TradeItemModel> participatedItems;
  final String tradeId;
  final TradePageController tradePageController;
  final num mortgaged;
  const TradeItemsRow({super.key, this.isCreatedByCurrentUser = false, required this.mainItem, required this.optionItems, required this.participatedItems, required this.tradeId,required this.tradePageController, required this.mortgaged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
         TradeItem(
          item:mainItem,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ItemDetailsPage(item: mainItem),
              ),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Column(
            children: [
              Tooltip(
                message: 'Forward comparison',
                waitDuration: const Duration(milliseconds: 400),
                child: GestureDetector(
                  onTap: isCreatedByCurrentUser
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TradeParticipatedItemsPage(items: participatedItems, tradeId: tradeId, tradePageController: tradePageController, mortgaged: mortgaged,),
                            ),
                          );
                        }
                      : null,
                  child: const Icon(Icons.arrow_forward, size: 32),
                ),
              ),
              Tooltip(
                message: 'Back comparison',
                waitDuration: const Duration(milliseconds: 400),
                child: GestureDetector(
                  onTap: isCreatedByCurrentUser
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TradeParticipatedItemsPage(items: participatedItems, tradeId: tradeId, tradePageController: tradePageController, mortgaged: mortgaged,),
                            ),
                          );
                        }
                      : null,
                  child: const Icon(Icons.arrow_back, size: 32),
                ),
              ),
            ],
          ),
        ),
        TradeItem(
          item:optionItems[0],
          onTap: () {
            if(optionItems.length > 1) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => TradeItemsOptionsPage(items: optionItems),
                ),
              );
            } else {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ItemDetailsPage(item: optionItems[0]),
                ),
              );
            }
          },
          optionCount: optionItems.length,
        ),
      ],
    );
  }
}


