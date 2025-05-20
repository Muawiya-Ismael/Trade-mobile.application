import 'package:flutter/material.dart';
import 'package:trade_app/services/firebase_trade_participation_service.dart';
import '../controllers/trades_page_controller.dart';
import '../models/trade_card_model.dart';
import '../widgets/trade_card/trade_card.dart';
import '../widgets/Buttons/seagment_control.dart';
class MyTrades extends StatefulWidget {
  const MyTrades({super.key});

  @override
  State<MyTrades> createState() => _MyTradesState();
}

class _MyTradesState extends State<MyTrades> {
  final TradePageController _tradePageController = TradePageController("");
  int _selectedSegment = 0;
  List<TradeCardModel> allTrades = [];

  final List<String> _segments = [
    'My Trades',
    'Success',
    'Pending',
    'Cancelled'
  ];

  @override
  void initState() {
    super.initState();
    // Get all trade cards
    allTrades = TradeCardModel.getTradeCardModel();
  }

  // Filter trades based on the selected segment
  List<TradeCardModel> _getFilteredTrades() {
    switch (_selectedSegment) {
      case 0: // All trades
        return allTrades;
      case 1: // Success
        return allTrades.where((trade) => trade.status == TradeStatus.success).toList();
      case 2: // Pending
        return allTrades.where((trade) => trade.status == TradeStatus.pending).toList();
      case 3: // Cancelled
        return allTrades.where((trade) => trade.status == TradeStatus.cancelled).toList();
      default:
        return allTrades;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredTrades = _getFilteredTrades();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trades'),
        elevation: 0,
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
            child: filteredTrades.isEmpty
                ? const Center(
              child: Text(
                'No trades found',
                style: TextStyle(fontSize: 16),
              ),
            )
                : LayoutBuilder(
              builder: (context, constraints) {
                return OrientationBuilder(
                  builder: (context, orientation) {
                    final isLandscape = orientation == Orientation.landscape;
                    double aspectRatio;
                    if (constraints.maxWidth < 1000) {
                      aspectRatio = constraints.maxWidth / 1000 + 0.15;
                      aspectRatio = aspectRatio.clamp(0.6, 1.0);
                    } else {
                      aspectRatio = 0.97;
                    }

                    if (isLandscape) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: aspectRatio,
                        ),
                        itemCount: filteredTrades.length,
                        itemBuilder: (context, index) {
                          return TradeCard(tradeCardModel: filteredTrades[index], tradeId: '', tradePageController: _tradePageController,);
                        },
                      );
                    }

                    // Default list view for portrait
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8.0,
                        horizontal: 8.0,
                      ),
                      itemCount: filteredTrades.length,
                      itemBuilder: (context, index) {
                        return TradeCard(tradeCardModel: filteredTrades[index], tradeId: '', tradePageController: _tradePageController,);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
