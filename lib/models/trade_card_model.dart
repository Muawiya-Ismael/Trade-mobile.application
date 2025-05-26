import 'package:json_annotation/json_annotation.dart';
import 'package:trade_app/models/trade_items_model.dart';

part 'trade_card_model.g.dart';

@JsonEnum()
enum TradeStatus {
  @JsonValue('success')
  success,
  @JsonValue('pending')
  pending,

}

@JsonSerializable()
class TradeCardModel {
  final String id;
  final String uid;
  final String categoryId;
  final String profileImage;
  final String name;
  final String date;
  final TradeItemsModel tradeItems;
  final int mortgaged;
  final TradeStatus status;

  TradeCardModel({
    required this.id,
    required this.uid,
    required this.categoryId,
    required this.profileImage,
    required this.name,
    required this.date,
    required this.tradeItems,
    this.mortgaged = 0,
    required this.status,
  });

  factory TradeCardModel.fromJson(Map<String, dynamic> json) =>
      _$TradeCardModelFromJson(json);

  Map<String, dynamic> toJson() => _$TradeCardModelToJson(this);


}