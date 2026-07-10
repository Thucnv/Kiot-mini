// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_group.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductGroupImpl _$$ProductGroupImplFromJson(Map<String, dynamic> json) =>
    _$ProductGroupImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      shopId: (json['shopId'] as num).toInt(),
      productCount: (json['productCount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$ProductGroupImplToJson(_$ProductGroupImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'shopId': instance.shopId,
      'productCount': instance.productCount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
