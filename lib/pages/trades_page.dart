import 'package:flutter/material.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../models/trade_card_model.dart';
import '../repositories/trade_repository.dart';
import '../services/firebase_trade_service.dart';
import '../widgets/in_category_appbar_widget.dart';
import '../widgets/trade_card/trade_card.dart';

class TradesPage extends StatefulWidget {
  final String categoryId;
  const TradesPage({super.key, required this.categoryId});

  @override
  State<TradesPage> createState() => _TradesPageState();
}

class _TradesPageState extends State<TradesPage> {
  late final TradePageController _controller;
  var scrollController = ScrollController();
  final TradeRepository tradeRepository = FirebaseTradeService();
  List<TradeCardModel> _filteredTrades = [];
  bool _isLoading = false;
  bool _searching = false;
  String _currentQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller = TradePageController(widget.categoryId)
      ..onStateChanged = _handleStateChanged
      ..onError = _handleError
      ..loadTrades();

    scrollController.addListener(_handleScroll);
    // _loadTrades('');
  }

  Future<void> _loadTrades(String query) async {
    setState(() => _isLoading = true);
    try {
      List<TradeCardModel> trades;
      // if (query.isEmpty) {
      //   trades = await tradeRepository.getTradesByCategory(widget.categoryId);
      // } else {
      trades = await tradeRepository.getTradesByCategoryAndName(
          widget.categoryId, query);
      // }
      setState(() {
        _filteredTrades = trades;
        _isLoading = false;
        _buildBody();
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ErrorConfirmationMassage.show(context, 'Failed to load trades: $e');
    }
  }

  void _handleScroll() {
    if (_currentQuery.isNotEmpty) return;

    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;

    if (currentScroll >= maxScroll) {
      _controller.loadMoreTrades();
    }
  }

  void _filterTrades(String query) {
    _searching = true;
    _currentQuery = query;
    _loadTrades(query);
  }

  List<TradeCardModel> get _visibleTrades {
    if (_currentQuery.isEmpty) return _controller.trades;
    return _filteredTrades;
  }

  @override
  void dispose() {
    scrollController.removeListener(_handleScroll);
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleStateChanged() => setState(() {});

  void _handleError(String message) {
    ErrorConfirmationMassage.show(context, message);
  }

  void _showSuccess(String message) {
    SuccessfulConfirmationMassage.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            InCategoryAppbarWidget(
              controller: _searchController,
              suggestions: _filteredTrades
                  .map((c) => c.tradeItems.mainItem.name)
                  .toSet()
                  .toList(),
              onQueryChanged: _filterTrades,
              categoryId: widget.categoryId,
              onTradeCreated: () async {
                _controller.setFlag = false;
                await _controller.loadTrades();
              },
            ),
            SliverFillRemaining(
              child: _buildBody(),
            )
          ],
        ),
      ),
    );
  }


  Widget _buildBody() {
    if (_controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller.trades.isEmpty) {
      return const Center(child: Text('No trades available'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return OrientationBuilder(
          builder: (context, orientation) {
            final isLandscape = orientation == Orientation.landscape;
            double aspectRatio = _calculateAspectRatio(constraints.maxWidth);

            return isLandscape
                ? _buildGridView(aspectRatio)
                : _buildListView();
          },
        );
      },
    );
  }

  double _calculateAspectRatio(double maxWidth) {
    if (maxWidth < 1000) {
      return (maxWidth / 1000 + 0.15).clamp(0.6, 1.0);
    }
    return 0.97;
  }

  Widget _buildGridView(double aspectRatio) {
    return GridView.builder(
      controller: scrollController,
      padding: const EdgeInsets.all(8),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: aspectRatio,
      ),
      itemCount:_searching?  _filteredTrades.length : _controller.trades.length,
      itemBuilder: (context, index) {
        return TradeCard(
          tradeCardModel: _searching? _filteredTrades[index] : _controller.trades[index],
          onDelete: () => _handleDeleteTrade(index),
          tradeId: _searching? _filteredTrades[index].id :_controller.trades[index].id,
          tradePageController: _controller,
        );
      },
    );
  }

  Future<void> _handleDeleteTrade(int index) async {
    final trade = _visibleTrades[index];
    await _controller.deleteTrade(trade.id);
    _showSuccess('Trade deleted successfully');
  }

  Widget _buildListView() {
    return RefreshIndicator(
      // onRefresh: _controller.loadTrades;
      onRefresh: () async {
        _searchController.clear();
        _filterTrades('');
        _controller.loadTrades();
      },
      child:
      ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        // itemCount: _controller.trades.length,
        itemCount:_searching?  _filteredTrades.length : _controller.trades.length,
        itemBuilder: (context, index) {
          return TradeCard(
            tradeCardModel: _searching? _filteredTrades[index] : _controller.trades[index],
            onDelete: () => _handleDeleteTrade(index),
            tradeId: _searching? _filteredTrades[index].id :_controller.trades[index].id,
            tradePageController: _controller,
          );
        },
      ),

    );
  }


}