import 'item_model.dart';

class TradeItemsModel{
  final TradeItemModel mainItem;
  final List<TradeItemModel> optionItems;
  final List<TradeItemModel> participatedItems;

  TradeItemsModel({
    required this.mainItem,
    required this.optionItems,
    this.participatedItems = const [],
  });


}