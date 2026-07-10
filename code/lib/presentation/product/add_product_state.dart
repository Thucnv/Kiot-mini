import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';

part 'add_product_state.freezed.dart';

@freezed
class AddProductState with _$AddProductState {
  const factory AddProductState({
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    String? errorMessage,
    int? editingProductId,
    String? originalSku,
    String? name,
    String? sku,
    int? groupId,
    int? price,
    int? costPrice,
    int? stock,
    String? unit,
    @Default(false) bool isRecipeRequired,
    @Default(true) bool isActive,
    String? description,
    @Default([]) List<String> imagePaths,
    Recipe? pendingRecipe,
  }) = _AddProductState;
  
  const AddProductState._();
}
