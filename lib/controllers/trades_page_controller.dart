import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_repository.dart';

class TradePageController {
  final TradeRepository _tradeRepository;
  final List<TradeCardModel> trades = [];
  bool isLoading = false;
  final String categoryId;

  VoidCallback? onStateChanged;
  Function(String)? onError;

  TradePageController(this.categoryId,{required TradeRepository tradeRepository})
      : _tradeRepository = tradeRepository;


  Future<void> loadTrades() async {
    _setLoading(true);
    try {
      final loadedTrades = await _tradeRepository.getTradesByCategory(categoryId);
      trades.clear();
      trades.addAll(loadedTrades);
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Error loading trades: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTrade(String tradeId) async {
    try {
      await _tradeRepository.deleteTrade(tradeId);
      trades.removeWhere((trade) => trade.id == tradeId);
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Error deleting trade: $e');
    }
  }

  void _setLoading(bool loading) {
    isLoading = loading;
    _notifyStateChanged();
  }

  void _notifyStateChanged() {
    onStateChanged?.call();
  }

  void dispose() {
    onStateChanged = null;
    onError = null;
  }
}