import 'package:flutter/material.dart';
import 'package:trade_app/controllers/trades_page_controller.dart';
import 'package:trade_app/widgets/confirmation_messages/error_consfirmation_massage.dart';
import 'package:trade_app/widgets/confirmation_messages/successful_confirmation_massage.dart';
import '../repositories/trade_repository.dart';
import '../widgets/trade_card/trade_card.dart';
import '../widgets/SingleCategoryAppbar.dart' as widgets;

class TradesPage extends StatefulWidget {
  final String categoryId;
  const TradesPage({super.key, required this.categoryId});

  @override
  State<TradesPage> createState() => _TradesPageState();
}

class _TradesPageState extends State<TradesPage> {
  late final TradePageController _controller;
  var scrollController = ScrollController();

  // @override
  // void initState() {
  //   super.initState();
  //   _controller = TradePageController(widget.categoryId)
  //     ..onStateChanged = _handleStateChanged
  //     ..onError = _handleError
  //     ..loadTrades();
  //
  //   scrollController.addListener(() {
  //     if (scrollController.position.pixels >=
  //         scrollController.position.maxScrollExtent) {
  //       _controller.loadTrades();
  //     }
  //   });
  // }
  //
  // @override
  // void dispose() {
  //   _controller.dispose();
  //   super.dispose();
  // }


  @override
  void initState() {
    super.initState();
    _controller = TradePageController(widget.categoryId)
      ..onStateChanged = _handleStateChanged
      ..onError = _handleError
      ..loadTrades();

    scrollController.addListener(_handleScroll);
  }

  void _handleScroll() {
    final maxScroll = scrollController.position.maxScrollExtent;
    final currentScroll = scrollController.position.pixels;

    if (currentScroll >= maxScroll) {
      _controller.loadMoreTrades();
    }
  }

  @override
  void dispose() {
    scrollController.removeListener(_handleScroll);
    _controller.dispose();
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
      appBar: widgets.SearchBar(
        categoryId: widget.categoryId,
        suggestions: [],
        onQueryChanged: (String) {},
        onTradeCreated: () async {
           _controller.setFlag = false;
          await _controller.loadTrades();
        },
      ),
      body: SafeArea(
        child: _buildBody(),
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
      itemCount: _controller.trades.length,
      itemBuilder: (context, index) {
        return TradeCard(
          tradeCardModel: _controller.trades[index],
          onDelete: () => _handleDeleteTrade(index),
          tradeId: _controller.trades[index].id,
          tradePageController: _controller,
        );
      },
    );
  }

  Future<void> _handleDeleteTrade(int index) async {
    final trade = _controller.trades[index];
    await _controller.deleteTrade(trade.id);
    _showSuccess('Trade deleted successfully');
  }

  Widget _buildListView() {
    return RefreshIndicator(
      onRefresh: _controller.loadTrades,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        itemCount: _controller.trades.length,
        itemBuilder: (context, index) {
          return TradeCard(
            tradeCardModel: _controller.trades[index],
            onDelete: () => _handleDeleteTrade(index),
            tradeId: _controller.trades[index].id,
            tradePageController: _controller,
          );
        },
      ),
    );
  }
}