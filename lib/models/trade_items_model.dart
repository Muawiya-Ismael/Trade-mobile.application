import 'package:json_annotation/json_annotation.dart';
import 'item_model.dart';

part 'trade_items_model.g.dart';

@JsonSerializable()
class TradeItemsModel{
  final TradeItemModel mainItem;
  final List<TradeItemModel> optionItems;
  final List<TradeItemModel> participatedItems;

  TradeItemsModel({
    required this.mainItem,
    required this.optionItems,
    this.participatedItems = const [],
  });

  factory TradeItemsModel.fromJson(Map<String, dynamic> json) =>
      _$TradeItemsModelFromJson(json);
  Map<String, dynamic> toJson() => _$TradeItemsModelToJson(this);

}