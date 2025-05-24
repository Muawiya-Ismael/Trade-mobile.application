import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_app/controllers/favorites_page_controller.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/widgets/favorite_trade/empty_favorites_state.dart';
import 'package:trade_app/widgets/favorite_trade/favorite_trade_card.dart';

class FavoriteTradesPage extends StatelessWidget {
  const FavoriteTradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => FavoritesPageController()..loadFavoriteTrades(),
      child: const _FavoriteTradesPageContent(),
    );
  }
}

class _FavoriteTradesPageContent extends StatefulWidget {
  const _FavoriteTradesPageContent();

  @override
  State<_FavoriteTradesPageContent> createState() => _FavoriteTradesPageContentState();
}

class _FavoriteTradesPageContentState extends State<_FavoriteTradesPageContent> {
  late final TradePageController _tradePageController;

  @override
  void initState() {
    super.initState();
    _tradePageController = TradePageController('all');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const Text('Favorite Trades'),
            Consumer<FavoritesPageController>(
              builder: (context, controller, child) {
                return StreamBuilder<List<String>>(
                  stream: controller.favoritesStream,
                  builder: (context, snapshot) {
                    final count = controller.favoriteTrades.length;
                    return Text(
                      '$count saved trade${count == 1 ? '' : 's'}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withOpacity(0.7),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
        centerTitle: true,
        elevation: 0,
      ),
      body: Consumer<FavoritesPageController>(
        builder: (context, controller, child) {

          if (controller.errorMessage != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(controller.errorMessage!),
                  backgroundColor: theme.colorScheme.error,
                ),
              );
            });
          }

          return Column(
            children: [
              if (!controller.isLoading && controller.favoriteTrades.isNotEmpty)
                _buildTradeCounter(theme, controller),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadFavoriteTrades,
                  child: _buildContent(controller),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTradeCounter(ThemeData theme, FavoritesPageController controller) {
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
            'You have ${controller.favoriteTrades.length} favorite trades',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(FavoritesPageController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.favoriteTrades.isEmpty) {
      return const EmptyFavoritesState();
    }

    return StreamBuilder<List<String>>(
      stream: controller.favoritesStream,
      builder: (context, snapshot) {
        final favoriteTrades = controller.favoriteTrades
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
              onRemove: () => _handleRemove(trade.id, context, controller),
              tradePageController: _tradePageController,
            );
          },
        );
      },
    );
  }

  Future<void> _handleRemove(String tradeId, BuildContext context, FavoritesPageController controller) async {
    await controller.removeFromFavorites(tradeId);
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Removed from favorites'),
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
    _tradePageController.dispose();
    super.dispose();
  }
}