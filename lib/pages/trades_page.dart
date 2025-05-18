import 'package:flutter/material.dart';
import '../models/trade_card_model.dart';
import '../widgets/trade_card/trade_card.dart'; // Assuming correct import path
import '../widgets/SingleCategoryAppbar.dart' as widgets;

class TradesPage extends StatefulWidget {
  const TradesPage({super.key});

  @override
  State<TradesPage> createState() => _TradesPageState();
}

class _TradesPageState extends State<TradesPage> {
  List<TradeCardModel> trades = [];

  @override
  void initState() {
    super.initState();
    _getInitialTrades(); // Fetch initial trades only once
  }

  void _getInitialTrades() {
    trades = TradeCardModel.getTradeCardModel();
  }

  void _addNewTrade(TradeCardModel newTrade) {
    setState(() {
      trades.insert(0, newTrade); // Add the new trade to the beginning of the list
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: widgets.SearchBar(suggestions: [], onQueryChanged: (String ) {  },),
      body: SafeArea(
        child: LayoutBuilder(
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
                    itemCount: trades.length,
                    itemBuilder: (context, index) {
                      return TradeCard(tradeCardModel: trades[index]);
                    },
                  );
                }

                // Default list view for portrait
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8.0,
                    horizontal: 8.0,
                  ),
                  itemCount: trades.length,
                  itemBuilder: (context, index) {
                    return TradeCard(tradeCardModel: trades[index]);
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

// title: SearchBar(),
// actions: [
//   IconButton(
//     icon: const Icon(Icons.create),
//     onPressed: () async {
//       final newTrade = await Navigator.pushNamed(context, '/createTradePage');
//       if (newTrade is TradeCardModel) {
//         _addNewTrade(newTrade);
//       }
//     },
//   ),
// ],