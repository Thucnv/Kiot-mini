import 'package:freezed_annotation/freezed_annotation.dart';

part 'recipe.freezed.dart';
part 'recipe.g.dart';

@freezed
class Recipe with _$Recipe {
  const factory Recipe({
    required int id,
    required int productId,
    String? description,
    required DateTime createdAt,
    required DateTime updatedAt,
    required List<RecipeItem> items,
  }) = _Recipe;

  factory Recipe.fromJson(Map<String, dynamic> json) => _$RecipeFromJson(json);
}

@freezed
class RecipeItem with _$RecipeItem {
  const factory RecipeItem({
    required int id,
    required int recipeId,
    required int materialId,
    required String materialName,
    required String materialUnit,
    required String materialSku,
    required int quantity, // quantity per unit of product
    required String unit,
  }) = _RecipeItem;

  factory RecipeItem.fromJson(Map<String, dynamic> json) => _$RecipeItemFromJson(json);
}
