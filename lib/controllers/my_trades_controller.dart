import 'package:flutter/material.dart';
import '../models/trade_card_model.dart';
import '../services/firebase_trade_service.dart';
import 'profile_data_controller.dart';

class MyTradesController extends ChangeNotifier {
  final FirebaseTradeService _tradeService = FirebaseTradeService();
  final ProfileDataController _profileController = ProfileDataController();

  List<TradeCardModel> allTrades = [];
  List<TradeCardModel> myCreatedTrades = [];
  bool isLoading = false;
  String errorMessage = '';

  Future<void> loadTrades() async {
    isLoading = true;
    errorMessage = '';
    notifyListeners();

    try {
      final userId = _profileController.currentUserId;

      if (userId.isEmpty) throw Exception('User ID is empty');

      allTrades = await _tradeService.getAllUserRelatedTrades(userId);
      myCreatedTrades = await _tradeService.getUserTrades(userId);
    } catch (e) {
      errorMessage = 'Failed to load trades: ${e.toString()}';
    }

    isLoading = false;
    notifyListeners();
  }

  List<TradeCardModel> getFilteredTrades(int segment) {
    switch (segment) {
      case 0:
        return allTrades;
      case 1:
        return myCreatedTrades;
      case 2:
        return allTrades.where((t) => t.status == TradeStatus.success).toList();
      case 3:
        return allTrades.where((t) => t.status == TradeStatus.pending).toList();
      default:
        return allTrades;
    }
  }
}
