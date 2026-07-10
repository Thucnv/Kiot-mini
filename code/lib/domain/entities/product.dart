import 'package:freezed_annotation/freezed_annotation.dart';

part 'product.freezed.dart';
part 'product.g.dart';

@freezed
class Product with _$Product {
  const factory Product({
    required int id,
    required String name,
    required String sku,
    int? categoryId,
    int? groupId,
    required int price,
    @Default(0) int costPrice,
    String? unit,
    String? description,
    @Default(false) bool isRecipeRequired,
    @Default(true) bool isActive,
    int? shopId,
    @Default(0) int stock,
    @Default(0) int recipeCapacity,
    @Default([]) List<String> imagePaths,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Product;

  factory Product.fromJson(Map<String, dynamic> json) => _$ProductFromJson(json);
}

@freezed
class Material with _$Material {
  const factory Material({
    required int id,
    required String name,
    required String sku,
    required String unit,
    @Default(0) int minStockAlert,
    int? shopId,
    @Default(0) int stock,
    @Default(0) int costPrice,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _Material;

  factory Material.fromJson(Map<String, dynamic> json) => _$MaterialFromJson(json);
}

@freezed
class InventoryItem with _$InventoryItem {
  const factory InventoryItem({
    required int id,
    required int itemId,
    required String itemType, // material or product
    required int quantity,
    @Default(0) int minStockAlert,
    required DateTime updatedAt,
  }) = _InventoryItem;

  factory InventoryItem.fromJson(Map<String, dynamic> json) => _$InventoryItemFromJson(json);
}
