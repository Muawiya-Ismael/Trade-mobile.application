import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:trade_app/controllers/favorites_page_controller.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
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
  State<_FavoriteTradesPageContent> createState() =>
      _FavoriteTradesPageContentState();
}

class _FavoriteTradesPageContentState extends State<_FavoriteTradesPageContent> {
  late final TradePageController tradePageController;

  @override
  void initState() {
    super.initState();
    tradePageController = TradePageController('all');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Consumer<FavoritesPageController>(
        builder: (context, controller, child) {
          _handleErrorDisplay(controller);
          return _buildPageContent(controller);
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: _buildAppBarTitle(),
      centerTitle: true,
      elevation: 0,
    );
  }

  Widget _buildAppBarTitle() {
    return Column(
      children: [
        const Text('Favorite Trades'),
        Consumer<FavoritesPageController>(
          builder: (context, controller, child) {
            final count = controller.favoriteTrades.length;
            return Text(
              '$count saved trade${count == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withOpacity(0.7),
              ),
            );
          },
        ),
      ],
    );
  }

  void _handleErrorDisplay(FavoritesPageController controller) {
    if (controller.errorMessage == null) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ErrorConfirmationMassage.show(context, controller.errorMessage!);
      }
    });
  }

  Widget _buildPageContent(FavoritesPageController controller) {
    return Column(
      children: [
        if (!controller.isLoading && controller.favoriteTrades.isNotEmpty)
          _buildTradeCounter(controller),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => controller.loadFavoriteTrades(),
            child: _buildMainContent(controller),
          ),
        ),
      ],
    );
  }

  Widget _buildTradeCounter(FavoritesPageController controller) {
    final theme = Theme.of(context);
    final count = controller.favoriteTrades.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.primary.withOpacity(0.2),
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
            'You have $count favorite trade${count == 1 ? '' : 's'}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(FavoritesPageController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.favoriteTrades.isEmpty) {
      return const EmptyFavoritesState();
    }

    return StreamBuilder<List<String>>(
      stream: controller.favoritesStream,
      builder: (context, snapshot) {
        final filteredTrades = controller.favoriteTrades
            .where((trade) => snapshot.data?.contains(trade.id) ?? true)
            .toList();

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: filteredTrades.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final trade = filteredTrades[index];
            return FavoriteTradeCard(
              trade: trade,
              onRemove: () => _handleTradeRemoval(trade.id, controller),
              tradePageController: tradePageController,
            );
          },
        );
      },
    );
  }

  Future<void> _handleTradeRemoval(
      String tradeId,
      FavoritesPageController controller,
      ) async {
    await controller.removeFromFavorites(tradeId);
    if (mounted) {
      SuccessfulConfirmationMassage.show(context, 'Removed from favorites');
    }
  }

  @override
  void dispose() {
    tradePageController.dispose();
    super.dispose();
  }
}