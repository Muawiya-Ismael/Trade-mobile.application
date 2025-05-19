// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trade_card_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

TradeCardModel _$TradeCardModelFromJson(Map<String, dynamic> json) =>
    TradeCardModel(
      id: json['id'] as String,
      uid: json['uid'] as String,
      categoryId: json['categoryId'] as String,
      profileImage: json['profileImage'] as String,
      name: json['name'] as String,
      date: json['date'] as String,
      tradeItems: TradeItemsModel.fromJson(
        json['tradeItems'] as Map<String, dynamic>,
      ),
      mortgaged: (json['mortgaged'] as num?)?.toInt() ?? 0,
      status: $enumDecode(_$TradeStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$TradeCardModelToJson(TradeCardModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'uid': instance.uid,
      'categoryId': instance.categoryId,
      'profileImage': instance.profileImage,
      'name': instance.name,
      'date': instance.date,
      'tradeItems': instance.tradeItems.toJson(),
      'mortgaged': instance.mortgaged,
      'status': _$TradeStatusEnumMap[instance.status]!,
    };

const _$TradeStatusEnumMap = {
  TradeStatus.success: 'success',
  TradeStatus.pending: 'pending',
  TradeStatus.cancelled: 'cancelled',
};
