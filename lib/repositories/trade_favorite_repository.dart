import '../models/trade_card_model.dart';

abstract class TradeFavoriteRepository {
  Future<bool> addToFavorites(String tradeId);
  Future<bool> removeFromFavorites(String tradeId);
  Future<List<String>> getFavoriteTrades();
  Future<bool> isFavorite(String tradeId);
  Future<List<TradeCardModel>> getTradesByIds(List<String> tradeIds);

  Stream<List<String>> favoritesStream();
}