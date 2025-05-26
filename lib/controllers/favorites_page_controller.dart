import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_favorite_repository.dart';
import 'package:trade_app/services/firebase_trade_favorite_service.dart';

class FavoritesPageController extends ChangeNotifier {
  final TradeFavoriteRepository _favoriteRepository = FirebaseTradeFavoriteService();

  final List<TradeCardModel> _favoriteTrades = [];
  bool _isLoading = false;
  String? _errorMessage;

  Stream<List<String>> get favoritesStream => _favoriteRepository.favoritesStream();

  List<TradeCardModel> get favoriteTrades => _favoriteTrades;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadFavoriteTrades() async {
    _setLoading(true);
    _clearError();

    try {
      final favoriteTradeIds = await _favoriteRepository.getFavoriteTrades();

      _favoriteTrades.clear();
      if (favoriteTradeIds.isNotEmpty) {
        _favoriteTrades.addAll(
          await _favoriteRepository.getTradesByIds(favoriteTradeIds),
        );
      }
      notifyListeners();
    } catch (e) {
      _setError('Failed to load favorite trades: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> removeFromFavorites(String tradeId) async {
    try {
      _setLoading(true);
      _clearError();

      await _favoriteRepository.removeFromFavorites(tradeId);
      _favoriteTrades.removeWhere((trade) => trade.id == tradeId);
      notifyListeners();
    } catch (e) {
      _setError('Failed to remove from favorites: $e');
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  @override
  void dispose() {
    super.dispose();
  }
}