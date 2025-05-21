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
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Trades'),
        centerTitle: true,
        elevation: 0,
      ),
      body: RefreshIndicator(
        onRefresh: _favoritesController.loadFavoriteTrades,
        child: _buildContent(),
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