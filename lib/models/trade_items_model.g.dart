// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_items_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TradeItemsModel _$TradeItemsModelFromJson(Map<String, dynamic> json) =>
    TradeItemsModel(
      mainItem: TradeItemModel.fromJson(
        json['mainItem'] as Map<String, dynamic>,
      ),
      optionItems:
          (json['optionItems'] as List<dynamic>)
              .map((e) => TradeItemModel.fromJson(e as Map<String, dynamic>))
              .toList(),
      participatedItems:
          (json['participatedItems'] as List<dynamic>?)
              ?.map((e) => TradeItemModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$TradeItemsModelToJson(TradeItemsModel instance) =>
    <String, dynamic>{
      'mainItem': instance.mainItem.toJson(),
      'optionItems': instance.optionItems.map((e) => e.toJson()).toList(),
      'participatedItems': instance.participatedItems,
    };
