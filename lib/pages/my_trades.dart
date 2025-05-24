import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/my_trades_controller.dart';
import '../controllers/trades_page_controller.dart';
import '../models/trade_card_model.dart';
import '../widgets/trade_card/trade_card.dart';
import '../widgets/Buttons/seagment_control.dart';
import '../widgets/confirmation_messages/error_consfirmation_massage.dart';
import '../widgets/confirmation_messages/successful_confirmation_massage.dart';

class MyTrades extends StatelessWidget {
  const MyTrades({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MyTradesController()..loadTrades(),
      child: const MyTradesBody(),
    );
  }
}

class MyTradesBody extends StatefulWidget {
  const MyTradesBody({super.key});

  @override
  State<MyTradesBody> createState() => _MyTradesBodyState();
}

class _MyTradesBodyState extends State<MyTradesBody> {
  final TradePageController _tradePageController = TradePageController("");
  int _selectedSegment = 0;

  final List<String> _segments = [
    'All Trades',
    'My Trades',
    'Success',
    'Pending',
  ];

  void _showSuccess(String message) {
    SuccessfulConfirmationMassage.show(context, message);
  }

  void _handleError(String message) {
    ErrorConfirmationMassage.show(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<MyTradesController>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trades'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.loadTrades,
          ),
        ],
      ),
      body: Column(
        children: [
          SegmentControl(
            segments: _segments,
            initialIndex: _selectedSegment,
            onSegmentTapped: (index) {
              setState(() {
                _selectedSegment = index;
              });
            },
          ),
          Expanded(
            child: controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : controller.errorMessage.isNotEmpty
                ? _buildError(controller)
                : _buildTradesList(controller),
          ),
        ],
      ),
    );
  }

  Widget _buildError(MyTradesController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(controller.errorMessage, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: controller.loadTrades,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildTradesList(MyTradesController controller) {
    final trades = controller.getFilteredTrades(_selectedSegment);

    if (trades.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              _getEmptyMessage(),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: controller.loadTrades,
      child: ListView.builder(
        padding: const EdgeInsets.all(8),
        itemCount: trades.length,
        itemBuilder: (context, index) {
          try {
            return TradeCard(
              tradeCardModel: trades[index],
              tradeId: trades[index].id,
              tradePageController: _tradePageController,
              onDelete: () async {
                try {
                  await _tradePageController.deleteTrade(trades[index].id);
                  _showSuccess('Trade deleted successfully');
                  await controller.loadTrades();
                } catch (e) {
                  _handleError('Failed to delete trade');
                }
              },
            );
          } catch (e) {
            return Card(
              child: ListTile(
                leading: Icon(Icons.error_outline, color: Colors.red.shade300),
                title: const Text('Error loading trade'),
                subtitle: Text(trades[index].name.isNotEmpty
                    ? 'Trade by: ${trades[index].name}'
                    : 'Unknown trade'),
              ),
            );
          }
        },
      ),
    );
  }

  String _getEmptyMessage() {
    switch (_selectedSegment) {
      case 0:
        return 'No trades found.\nCreate or participate!';
      case 1:
        return 'You haven\'t created any trades yet.';
      case 2:
        return 'No successful trades yet.';
      case 3:
        return 'No pending trades.';
      default:
        return 'No trades found.';
    }
  }}