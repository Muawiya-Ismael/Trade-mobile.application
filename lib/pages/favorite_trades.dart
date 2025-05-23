import 'package:flutter/material.dart';
import 'package:trade_app/controllers/favorites_page_controller.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/widgets/favorite_trade/empty_favorites_state.dart';
import 'package:trade_app/widgets/favorite_trade/favorite_trade_card.dart';

class FavoriteTradesPage extends StatefulWidget {
  const FavoriteTradesPage({super.key});

  @override
  State<FavoriteTradesPage> createState() => _FavoriteTradesPageState();
}

class _FavoriteTradesPageState extends State<FavoriteTradesPage> {
  late final FavoritesPageController _favoritesController;
  late final TradePageController _tradePageController;

  @override
  void initState() {
    super.initState();
    _favoritesController = FavoritesPageController();
    _tradePageController = TradePageController('all');
    _favoritesController.onStateChanged = _refreshUI;
    _favoritesController.loadFavoriteTrades();
  }

  void _refreshUI() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Favorite Trades'),
            StreamBuilder<List<String>>(
              stream: _favoritesController.favoritesStream,
              builder: (context, snapshot) {
                final count = _favoritesController.favoriteTrades.length;
                return Text(
                  '$count saved trade${count == 1 ? '' : 's'}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7),
                  ),
                );
              },
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Column(
        children: [
          if (!_favoritesController.isLoading && _favoritesController.favoriteTrades.isNotEmpty)
            _buildTradeCounter(theme),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _favoritesController.loadFavoriteTrades,
              child: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTradeCounter(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.star,
            color: theme.colorScheme.primary,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            'You have ${_favoritesController.favoriteTrades.length} favorite trades',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_favoritesController.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_favoritesController.favoriteTrades.isEmpty) {
      return const EmptyFavoritesState();
    }

    return StreamBuilder<List<String>>(
      stream: _favoritesController.favoritesStream,
      builder: (context, snapshot) {
        final favoriteTrades = _favoritesController.favoriteTrades
            .where((trade) => snapshot.data?.contains(trade.id) ?? true)
            .toList();

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: favoriteTrades.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final trade = favoriteTrades[index];
            return FavoriteTradeCard(
              trade: trade,
              onRemove: () => _handleRemove(trade.id, context),
              tradePageController: _tradePageController,
            );
          },
        );
      },
    );
  }

  Future<void> _handleRemove(String tradeId, BuildContext context) async {
    await _favoritesController.removeFromFavorites(tradeId);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed from favorites'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            _tradePageController.addToFavorites(tradeId);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _favoritesController.dispose();
    _tradePageController.dispose();
    super.dispose();
  }
}