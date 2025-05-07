import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/trade_card_model.dart';
import '../widgets/trade_card/trade_card.dart';

class TradesPage extends StatefulWidget {
  const TradesPage({super.key});

  @override
  State<TradesPage> createState() => _TradesPageState();
}

class _TradesPageState extends State<TradesPage> {
  List<TradeCardModel> trades = [];

  void _getTrades() {
    trades = TradeCardModel.getTradeCardModel();
  }

  @override
  Widget build(BuildContext context) {
    _getTrades();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trade Page'),
      ),
      body: SafeArea(
        child: OrientationBuilder(
          builder: (context, orientation) {
            if (orientation == Orientation.landscape) {
              return GridView.builder(
                padding: const EdgeInsets.all(8),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // Two items per row
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 0.97,
                ),
                itemCount: trades.length,
                itemBuilder: (context, index) {
                  return TradeCard(tradeCardModel: trades[index]);
                },
              );
            }
            // Default list view for portrait
            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
              itemCount: trades.length,
              itemBuilder: (context, index) {
                return TradeCard(tradeCardModel: trades[index]);
              },
            );
          },
        ),
      ),
    );
  }
}


