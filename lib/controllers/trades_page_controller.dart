import 'dart:async';

import 'package:flutter/material.dart';
import 'package:trade_app/controllers/profile_data_controller.dart';
import 'package:trade_app/models/item_model.dart';
import 'package:trade_app/models/trade_card_model.dart';
import 'package:trade_app/repositories/trade_favorite_repository.dart';
import 'package:trade_app/repositories/trade_repository.dart';
import 'package:trade_app/repositories/trade_suggestion_repository.dart';
import 'package:trade_app/services/firebase_trade_participation_service.dart';

import '../repositories/trade_participation_repository.dart';
import '../services/firebase_trade_favorite_service.dart';
import '../services/firebase_trade_item_suggestion_service.dart';
import '../services/firebase_trade_service.dart';

class TradePageController {
  final TradeRepository _tradeRepository = FirebaseTradeService();
  final TradeParticipationRepository _participationRepository = FirebaseTradeParticipationService();
  final TradeItemSuggestionRepository _tradeItemSuggestionRepository = FirebaseTradeItemSuggestionService();
  // final TradeFavoriteRepository _tradeFavoriteRepository = FirebaseTradeFavoriteService();
  final ProfileDataController profileDataController = ProfileDataController();
  final TradeFavoriteRepository _favoriteRepository = FirebaseTradeFavoriteService();


  final List<TradeCardModel> trades = [];
  bool isLoading = false;
  bool isParticipatingLoading = false;
  final String categoryId;
  var lastDoc;
  bool flag = false;

  set setFlag(bool value) {
    flag = value;
  }
  bool get getFlag => flag;
  //final Map<String, bool> _participationStatus = {};

  VoidCallback? onStateChanged;
  Function(String)? onError;

  TradePageController(this.categoryId);

  // Future<void> loadTrades() async {
  //   _setLoading(true);
  //   try {
  //     final loadedTrades = await _tradeRepository.getTradesByCategory(categoryId);
  //     trades.clear();
  //     trades.addAll(loadedTrades);
  //     _notifyStateChanged();
  //   } catch (e) {
  //     onError?.call('Error loading trades: $e');
  //   } finally {
  //     _setLoading(false);
  //   }
  // }

  bool _isLoadingMore = false;

  Future<void> loadMoreTrades() async {
    if (_isLoadingMore || isLoading) {
      return;
    }

    _isLoadingMore = true;
    try {
      final loadedTrades = await _tradeRepository.getMoreTradesByCategory(categoryId);

        trades.addAll(loadedTrades);
        _notifyStateChanged();

    } catch (e) {
      onError?.call('Error loading more trades: $e');
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> loadTrades() async {
    _setLoading(true);
    try {
      if(flag == false){
        trades.clear();
      }
      //trades.clear();
      final loadedTrades = flag ? await _tradeRepository.getMoreTradesByCategory(categoryId) : await _tradeRepository.getTradesByCategory(categoryId);
      //final loadedTrades = await _tradeRepository.getMoreTradesByCategory(categoryId);

      flag = true;
      trades.addAll(loadedTrades);
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Error loading trades: $e');
      trades.clear();
      _notifyStateChanged();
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

  void _setParticipatingLoading(bool loading) {
    isParticipatingLoading = loading;
    _notifyStateChanged();
  }

  Future<void> completeTrade(String tradeId) async {
    try {
      _setLoading(true);
      final success = await _tradeRepository.finishTrade(tradeId);
      if (success) {
        await loadTrades();
        _notifyStateChanged();
      }
    } catch (e) {
      onError?.call('Error completing trade: $e');
    } finally {
      _setLoading(false);
    }
  }

  // Future<void> checkAllParticipationStatus() async {
  //   try {
  //     for (final trade in trades) {
  //       _participationStatus[trade.id] = await _participationRepository.isParticipated(trade.id);
  //     }
  //     _notifyStateChanged();
  //   } catch (e) {
  //     onError?.call('Error checking participation status: $e');
  //   }
  // }

  Future<void> checkParticipationStatus(String tradeId) async {
    try {
      //_participationStatus[tradeId] = await _participationRepository.isParticipated(tradeId);
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Error checking participation status: $e');
    }
  }

  Future<bool> participateInTrade(TradeItemModel item, String tradeId) async {
    try {
      _setParticipatingLoading(true);
      final success = await _participationRepository.participateInTrade(item, tradeId);
      if (success) {
        //_participationStatus[tradeId] = true;
        await loadTrades();
      }
      return true;
    } catch (e) {
      onError?.call('Error participating in trade: $e');
    }
    // finally {
    //   _setParticipatingLoading(false);
    // }
    return false;
  }

  // Future<bool> withdrawFromTrade(String tradeId) async {
  //   try {
  //     _setParticipatingLoading(true);
  //     final success = await _participationRepository.withdrawFromTrade(tradeId);
  //     if (success) {
  //       //_participationStatus[tradeId] = false;
  //       await loadTrades();
  //     }
  //     return true;
  //   } catch (e) {
  //     onError?.call('Error withdrawing from trade: $e');
  //   }
  //   return false;
  // }

  Future<void> withdrawFromTrade(String tradeId) async {
    try {
      _setParticipatingLoading(true);
      await _participationRepository.withdrawFromTrade(tradeId);
      // _participationStatus[tradeId] = false;
      _notifyStateChanged();
    } catch (e) {
      onError?.call('Error withdrawing from trade: $e');
      rethrow;
    }
    // finally {
    //   _setParticipatingLoading(false);
    // }
  }

  // bool isParticipated(String tradeId) {
  //   //return _participationStatus[tradeId] ?? false;
  //   return _tradeParticipationStatus[tradeId] ?? false;
  //
  // }

  final Map<String, bool> _tradeParticipationStatus = {};

  Future<bool> checkTradeParticipation(String tradeId) async {
    try {
      final isParticipated = await _participationRepository.isParticipated(tradeId);
      _tradeParticipationStatus[tradeId] = isParticipated;
      _notifyStateChanged();
      return isParticipated;
    } catch (e) {
      onError?.call('Error checking participation for trade $tradeId: $e');
      return false;
    }
  }

  Future <bool> suggestItem(TradeItemModel item, String tradeId) async {
    try {
      final success = await _tradeItemSuggestionRepository.suggestItem(item, tradeId);
      if (success) {
        flag = false;
        await loadTrades();
      }
      return true;
    } catch (e) {
      onError?.call('Error suggesting item: $e');
    }
    return false;
  }

  Future<bool> addToFavorites(String tradeId) async {
    try {
      return await _favoriteRepository.addToFavorites(tradeId);
    } catch (e) {
      debugPrint('Error adding to favorites: $e');
      throw Exception('Failed to add to favorites');
    }
  }

  Future<bool> removeFromFavorites(String tradeId) async {
    try {
      return await _favoriteRepository.removeFromFavorites(tradeId);
    } catch (e) {
      debugPrint('Error removing from favorites: $e');
      throw Exception('Failed to remove from favorites');
    }
  }


  Future<bool> isFavorite(String tradeId) async {
    try {
      final isFavorite = await _favoriteRepository.isFavorite(tradeId);
      return isFavorite;
    } catch (e) {
      onError?.call('Error checking favorite status: $e');
      return false;
    }
  }


  Future<bool> checkTradeFavorite(String tradeId) async {
    try {
      return await _favoriteRepository.isFavorite(tradeId);
    } catch (e) {
      debugPrint('Error checking favorite status: $e');
      return false;
    }
  }

  Future<List<String>> getFavoriteTrades() async {
    try {
      return await _favoriteRepository.getFavoriteTrades();
    } catch (e) {
      debugPrint('Error getting all favorites: $e');
      return [];
    }
  }

  Stream<List<String>> getFavoritesStream() {
    final service = _favoriteRepository as FirebaseTradeFavoriteService;
    return service.favoritesStream();
  }
}