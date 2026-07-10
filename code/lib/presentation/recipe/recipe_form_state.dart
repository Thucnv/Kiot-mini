import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';

part 'recipe_form_state.freezed.dart';

@freezed
class RecipeFormState with _$RecipeFormState {
  const factory RecipeFormState({
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? errorMessage,
    Recipe? recipe,
    Product? targetProduct,
    @Default([]) List<RecipeItem> items,
    String? recipeCode,
    @Default('') String description,
    @Default([]) List<Material> availableMaterials,
  }) = _RecipeFormState;
}
