import 'package:json_annotation/json_annotation.dart';
part 'item_model.g.dart';
@JsonSerializable()
class TradeItemModel{
  final String uid;
  final String name;
  final String description;
  final List<String> images;

  TradeItemModel({
    required this.uid,
    required this.name,
    required this.description,
    required this.images,
  });
  factory TradeItemModel.fromJson(Map<String, dynamic> json) =>
      _$TradeItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$TradeItemModelToJson(this);
}