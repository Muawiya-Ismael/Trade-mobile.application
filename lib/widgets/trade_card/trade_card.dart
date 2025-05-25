import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/widgets/trade_card/trade_items_row.dart';
import '../../controllers/profile_data_controller.dart';
import '../../controllers/trades_page_controller.dart';
import '../../pages/trade_item_details_page.dart';
import 'action_buttons_row.dart';
import 'trade_card_header.dart';
import 'description_box.dart';

class TradeCard extends StatelessWidget {
  final TradeCardModel tradeCardModel;
  final VoidCallback? onDelete;
  final String tradeId;
  final TradePageController tradePageController;

  const TradeCard({super.key,required this.tradeCardModel ,this.onDelete,required this.tradeId, required this.tradePageController});

  @override
  Widget build(BuildContext context) {
    final ProfileDataController profileDataController = ProfileDataController();
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CardHeader(showMenu: tradeCardModel.uid == profileDataController.currentUserId,name: tradeCardModel.name, date: tradeCardModel.date,profileImage: tradeCardModel.profileImage,
              onDelete: onDelete,
              ),
            const SizedBox(height: 16),
            TradeItemsRow(
              isCreatedByCurrentUser: tradeCardModel.uid == profileDataController.currentUserId,
              mainItem: tradeCardModel.tradeItems.mainItem,
              optionItems:tradeCardModel.tradeItems.optionItems,
              participatedItems: tradeCardModel.tradeItems.participatedItems,
              tradeId:tradeId,
              tradePageController: tradePageController,
              mortgaged: tradeCardModel.mortgaged,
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
            if (!(tradeCardModel.uid == profileDataController.currentUserId)) const SizedBox(height: 16),
            if (!(tradeCardModel.uid == profileDataController.currentUserId))
              ActionButtonsRow(
                items: tradeCardModel.tradeItems.optionItems,
                tradeId: tradeId,
                tradePageController: tradePageController,
                mortgaged : tradeCardModel.mortgaged,

              ),
          ],
        ),
      ),
    );
  }
}