// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$RecipeImpl _$$RecipeImplFromJson(Map<String, dynamic> json) => _$RecipeImpl(
      id: (json['id'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      description: json['description'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => RecipeItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$$RecipeImplToJson(_$RecipeImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'description': instance.description,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'items': instance.items,
    };

_$RecipeItemImpl _$$RecipeItemImplFromJson(Map<String, dynamic> json) =>
    _$RecipeItemImpl(
      id: (json['id'] as num).toInt(),
      recipeId: (json['recipeId'] as num).toInt(),
      materialId: (json['materialId'] as num).toInt(),
      materialName: json['materialName'] as String,
      materialUnit: json['materialUnit'] as String,
      materialSku: json['materialSku'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unit: json['unit'] as String,
    );

Map<String, dynamic> _$$RecipeItemImplToJson(_$RecipeItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'recipeId': instance.recipeId,
      'materialId': instance.materialId,
      'materialName': instance.materialName,
      'materialUnit': instance.materialUnit,
      'materialSku': instance.materialSku,
      'quantity': instance.quantity,
      'unit': instance.unit,
    };
