import 'package:flutter/material.dart';
import '../../controllers/trades_page_controller.dart';
import '../../models/item_model.dart';
import '../Buttons/icon_toggle_button.dart';
import '../Buttons/participation_suggestion_toggle_button.dart';
import '../confirmation_messages/successful_confirmation_massage.dart';

class ActionButtonsRow extends StatefulWidget {
  final List<TradeItemModel> items;
  final String tradeId;
  final TradePageController tradePageController;
  final num mortgaged;
  const ActionButtonsRow({
    super.key,
    required this.items,
    required this.tradePageController,
    required this.tradeId,
    required this.mortgaged,
  });

  @override
  State<ActionButtonsRow> createState() => _ActionButtonsRowState();
}

class _ActionButtonsRowState extends State<ActionButtonsRow> {
  bool _inFavorites = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      final isFavorite = await widget.tradePageController.checkTradeFavorite(widget.tradeId);
      if (mounted) {
        setState(() {
          _inFavorites = isFavorite;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _inFavorites = false;
          _isLoading = false;
        });
      }
      debugPrint("Error loading favorite status: $e");
    }
  }

  Future<void> _toggleFavoriteStatus() async {
    setState(() {
      _isLoading = true;
    });

    try {
      bool success;
      if (_inFavorites) {
        success = await widget.tradePageController.removeFromFavorites(widget.tradeId);
      } else {
        success = await widget.tradePageController.addToFavorites(widget.tradeId);
      }

      if (success && mounted) {
        setState(() {
          _inFavorites = !_inFavorites;
          _isLoading = false;
        });

        SuccessfulConfirmationMassage.show(
            context,
            _inFavorites ? "Added to favorites" : "Removed from favorites"
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error updating favorite status: $e"))
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isNarrowScreen = constraints.maxWidth < 200;

        final favoriteButton = _isLoading
            ? const SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2)
        )
            : IconToggleButton(
          iconOff: _inFavorites ? Icons.star : Icons.star_border,
          iconOn: _inFavorites ? Icons.star : Icons.star_border,
          initialState: _inFavorites,
          tooltip: _inFavorites ? "Remove from favorites" : "Add to favorites",
          onPressed: _toggleFavoriteStatus,
        );

        final suggestionButton = ParticipationSuggestionToggleButton(
          iconOn: Icons.add,
          iconOff: Icons.add,
          tooltip: "Suggest a new trade option",
          items: [],
          isSuggestionMode: true,
          tradeId: widget.tradeId,
          tradePageController: widget.tradePageController,
          mortgaged: widget.mortgaged,
        );


        final participateButton = ParticipationSuggestionToggleButton(
          iconOn: Icons.check_circle,
          iconOff: Icons.radio_button_unchecked,
          tooltip: "Participate in this trade",
          items: widget.items,
          isSuggestionMode: false,
          tradeId: widget.tradeId,
          tradePageController: widget.tradePageController,
          mortgaged: widget.mortgaged,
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