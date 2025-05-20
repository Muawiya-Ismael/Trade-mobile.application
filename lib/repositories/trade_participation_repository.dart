import '../models/item_model.dart';

abstract class TradeParticipationRepository {
  Future<bool> participateInTrade(TradeItemModel item,String tradeId);
  Future<bool> withdrawFromTrade(String tradeId);
  Future<bool> isParticipated(String tradeId);
}