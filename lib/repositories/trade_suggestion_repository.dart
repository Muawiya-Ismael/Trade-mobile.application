import '../models/item_model.dart';

abstract class TradeItemSuggestionRepository{
  Future<bool> suggestItem(TradeItemModel item,String tradeId);
}