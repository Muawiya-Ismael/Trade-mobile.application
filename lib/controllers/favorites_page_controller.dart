import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_favorite_repository.dart';
import 'package:trade_app/repositories/trade_repository.dart';
import 'package:trade_app/services/firebase_trade_favorite_service.dart';
import 'package:trade_app/services/firebase_trade_service.dart';

class FavoritesPageController {
  final TradeRepository _tradeRepository = FirebaseTradeService();
  final TradeFavoriteRepository _favoriteRepository = FirebaseTradeFavoriteService();

  final List<TradeCardModel> _favoriteTrades = [];
  bool _isLoading = false;

  Stream<List<String>> get favoritesStream => _favoriteRepository.favoritesStream();

  VoidCallback? onStateChanged;
  Function(String)? onError;

  List<TradeCardModel> get favoriteTrades => _favoriteTrades;
  bool get isLoading => _isLoading;

  void dispose() {
    onStateChanged = null;
    onError = null;
  }

  Future<void> loadFavoriteTrades() async {
    _setLoading(true);
    try {
      final favoriteTradeIds = await _favoriteRepository.getFavoriteTrades();
      final allTrades = await _tradeRepository.getAllTrades();

      _favoriteTrades.clear();
      _favoriteTrades.addAll(
        allTrades.where((trade) => favoriteTradeIds.contains(trade.id)),
      );
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Failed to load favorite trades: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeFromFavorites(String tradeId) async {
    try {
      _setLoading(true);
      await _favoriteRepository.removeFromFavorites(tradeId);
      _favoriteTrades.removeWhere((trade) => trade.id == tradeId);
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Failed to remove from favorites: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    _notifyStateChanged();
  }

  void _notifyStateChanged() {
    onStateChanged?.call();
  }
}