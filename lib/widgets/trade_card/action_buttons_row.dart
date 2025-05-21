import 'package:flutter/material.dart';
import '../../controllers/trades_page_controller.dart';
import '../../models/item_model.dart';
import '../../repositories/trade_participation_repository.dart';
import '../Buttons/icon_toggle_button.dart';
import '../Buttons/participation_suggestion_toggle_button.dart';
import '../confirmation_messages/successful_confirmation_massage.dart';

class ActionButtonsRow extends StatefulWidget {
  final List<TradeItemModel> items;
  final String tradeId;
  final TradePageController tradePageController;
  const ActionButtonsRow({super.key, required this.items, required this.tradePageController, required this.tradeId});

  @override
  State<ActionButtonsRow> createState() => _ActionButtonsRowState();
}

class _ActionButtonsRowState extends State<ActionButtonsRow> {
  @override
  Widget build(BuildContext context) {
    bool inFavorites = false;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrowScreen = constraints.maxWidth < 200;
        final favoriteButton =  IconToggleButton(
          iconOff: Icons.star_border,
          iconOn: Icons.star,
          initialState: inFavorites,
          tooltip: "Add to favorites",
          onPressed: () async {
            // SuccessfulConfirmationMassage.show(context, inFavorites? "Removed from favorites" : "Added to favorites");
            // inFavorites = !inFavorites;

            inFavorites = await widget.tradePageController.checkTradeFavorite(widget.tradeId);
            try {
              if (inFavorites) {
                await widget.tradePageController.removeFromFavorites(widget.tradeId);
              } else {
                await widget.tradePageController.addToFavorites(widget.tradeId);
              }
              // Update the local state after successful operation
              inFavorites = !inFavorites;
              SuccessfulConfirmationMassage.show(
                  context,
                  inFavorites ? "Added to favorites" : "Removed from favorites"
              );
            } catch (e) {
              throw Exception("Error updating favorite status: $e");
            }
          },
        );

        final suggestionButton = ParticipationSuggestionToggleButton(
          iconOn: Icons.add,
          iconOff: Icons.add,
          tooltip: "Suggest a new trade option",
          items: [],
          isSuggestionMode: true,
          tradeId: widget.tradeId,
          tradePageController: widget.tradePageController,
        );


        final participateButton = ParticipationSuggestionToggleButton(
          iconOn: Icons.check_circle,
          iconOff: Icons.radio_button_unchecked,
          tooltip: "Participate in this trade",
          items: widget.items,
          isSuggestionMode: false,
          tradeId: widget.tradeId,
          tradePageController: widget.tradePageController,
        );

        // Action buttons group
        final actionButtons = Row(
          children: [
            suggestionButton,
            const SizedBox(width: 10),
            participateButton,
          ],
        );

        return isNarrowScreen
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: favoriteButton),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: actionButtons),
          ],
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [favoriteButton, actionButtons],
        );
      },
    );
  }
}