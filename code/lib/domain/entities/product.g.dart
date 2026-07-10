// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ProductImpl _$$ProductImplFromJson(Map<String, dynamic> json) =>
    _$ProductImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      sku: json['sku'] as String,
      categoryId: (json['categoryId'] as num?)?.toInt(),
      groupId: (json['groupId'] as num?)?.toInt(),
      price: (json['price'] as num).toInt(),
      costPrice: (json['costPrice'] as num?)?.toInt() ?? 0,
      unit: json['unit'] as String?,
      description: json['description'] as String?,
      isRecipeRequired: json['isRecipeRequired'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      shopId: (json['shopId'] as num?)?.toInt(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      recipeCapacity: (json['recipeCapacity'] as num?)?.toInt() ?? 0,
      imagePaths: (json['imagePaths'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$ProductImplToJson(_$ProductImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sku': instance.sku,
      'categoryId': instance.categoryId,
      'groupId': instance.groupId,
      'price': instance.price,
      'costPrice': instance.costPrice,
      'unit': instance.unit,
      'description': instance.description,
      'isRecipeRequired': instance.isRecipeRequired,
      'isActive': instance.isActive,
      'shopId': instance.shopId,
      'stock': instance.stock,
      'recipeCapacity': instance.recipeCapacity,
      'imagePaths': instance.imagePaths,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_$MaterialImpl _$$MaterialImplFromJson(Map<String, dynamic> json) =>
    _$MaterialImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      sku: json['sku'] as String,
      unit: json['unit'] as String,
      minStockAlert: (json['minStockAlert'] as num?)?.toInt() ?? 0,
      shopId: (json['shopId'] as num?)?.toInt(),
      stock: (json['stock'] as num?)?.toInt() ?? 0,
      costPrice: (json['costPrice'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$MaterialImplToJson(_$MaterialImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'sku': instance.sku,
      'unit': instance.unit,
      'minStockAlert': instance.minStockAlert,
      'shopId': instance.shopId,
      'stock': instance.stock,
      'costPrice': instance.costPrice,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

_$InventoryItemImpl _$$InventoryItemImplFromJson(Map<String, dynamic> json) =>
    _$InventoryItemImpl(
      id: (json['id'] as num).toInt(),
      itemId: (json['itemId'] as num).toInt(),
      itemType: json['itemType'] as String,
      quantity: (json['quantity'] as num).toInt(),
      minStockAlert: (json['minStockAlert'] as num?)?.toInt() ?? 0,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$InventoryItemImplToJson(_$InventoryItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'itemId': instance.itemId,
      'itemType': instance.itemType,
      'quantity': instance.quantity,
      'minStockAlert': instance.minStockAlert,
      'updatedAt': instance.updatedAt.toIso8601String(),
    };
