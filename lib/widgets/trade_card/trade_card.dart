import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/widgets/trade_card/trade_items_row.dart';
import '../../pages/trade_item_details_page.dart';
import 'action_buttons_row.dart';
import 'trade_card_header.dart';
import 'description_box.dart';

class TradeCard extends StatelessWidget {
  final TradeCardModel tradeCardModel;
  const TradeCard({super.key,required this.tradeCardModel});

  @override
  Widget build(BuildContext context) {

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CardHeader(showMenu: tradeCardModel.isCreatedByCurrentUser,name: tradeCardModel.name, date: tradeCardModel.date,profileImage: tradeCardModel.profileImage,),
            const SizedBox(height: 16),
            TradeItemsRow(
              isCreatedByCurrentUser: tradeCardModel.isCreatedByCurrentUser,
              mainItem: tradeCardModel.tradeItems.mainItem,
              optionItems:tradeCardModel.tradeItems.optionItems,
              participatedItems: tradeCardModel.tradeItems.participatedItems,
            ),

            const SizedBox(height: 16),
            DescriptionBox(
              mortgaged: tradeCardModel.mortgaged,
              description: tradeCardModel.tradeItems.mainItem.description,
              onTap: () {
                Navigator.push(
                  context,
                    MaterialPageRoute(
                    builder: (context) => ItemDetailsPage(item: tradeCardModel.tradeItems.mainItem),
                    ),
                  );
                },
            ),
            if (!tradeCardModel.isCreatedByCurrentUser) const SizedBox(height: 16),
            if (!tradeCardModel.isCreatedByCurrentUser) ActionButtonsRow(items: tradeCardModel.tradeItems.optionItems,),
          ],
        ),
      ),
    );
  }
}