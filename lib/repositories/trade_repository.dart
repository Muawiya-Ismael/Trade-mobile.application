import 'package:trade_app/models/trade_card_model.dart';

abstract class TradeRepository {
  Future<String> createTrade(TradeCardModel trade);
  Future<List<TradeCardModel>> getAllTrades();
  Future<void> deleteTrade(String tradeId);
  Future<List<TradeCardModel>> getUserTrades(String userId);
  Future<List<TradeCardModel>> getTradesByCategory(String categoryId);
  Future<List<TradeCardModel>> getMoreTradesByCategory(String categoryId);
  Future<List<TradeCardModel>> getTradesByStatus(TradeStatus status);
  Future<bool> finishTrade(String tradeId);
  Future<List<TradeCardModel>> getTradesByCategoryAndName(String categoryId, String name);

}