import 'package:flutter/material.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/widgets/trade_card/trade_card.dart';

class FavoriteTradeCard extends StatelessWidget {
  final TradeCardModel trade;
  final VoidCallback onRemove;
  final TradePageController tradePageController;

  const FavoriteTradeCard({
    super.key,
    required this.trade,
    required this.onRemove,
    required this.tradePageController,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(trade.id),
      direction: DismissDirection.endToStart,
      background: _buildDismissibleBackground(),
      confirmDismiss: (direction) => _confirmDismiss(context),
      onDismissed: (direction) => onRemove(),
      child: TradeCard(
        tradeCardModel: trade,
        tradeId: trade.id,
        tradePageController: tradePageController,
        onDelete: () {},
      ),
    );
  }

  Widget _buildDismissibleBackground() {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      color: Colors.red,
      child: const Icon(Icons.delete, color: Colors.white),
    );
  }

  Future<bool?> _confirmDismiss(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from favorites?'),
        content: const Text('This trade will be removed from your favorites'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}