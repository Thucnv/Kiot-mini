import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'recipe_form_state.dart';

class RecipeFormNotifier extends StateNotifier<RecipeFormState> {
  final ProductRepository repository;
  final int shopId;
  final Product? product;
  final Recipe? initialRecipe;

  RecipeFormNotifier({
    required this.repository,
    required this.shopId,
    this.product,
    this.initialRecipe,
  }) : super(const RecipeFormState()) {
    _init();
  }

  Future<void> _init() async {
    state = state.copyWith(isLoading: true, targetProduct: product);
    
    try {
      // Load materials
      final materialsResult = await repository.getMaterials(shopId);
      materialsResult.fold(
        (l) => state = state.copyWith(errorMessage: l.toString()),
        (r) => state = state.copyWith(availableMaterials: r),
      );

      if (initialRecipe != null) {
        state = state.copyWith(
          recipe: initialRecipe,
          items: initialRecipe!.items,
          description: initialRecipe!.description ?? '',
          recipeCode: product != null ? 'RECIPE-${product!.sku}' : 'RECIPE-NEW',
        );
      } else if (product != null && product!.id > 0) {
        final recipeResult = await repository.getRecipeByProductId(product!.id);
        recipeResult.fold(
          (l) => state = state.copyWith(errorMessage: l.toString()),
          (r) {
            if (r != null) {
              state = state.copyWith(
                recipe: r,
                items: r.items,
                description: r.description ?? '',
                recipeCode: 'RECIPE-${product!.sku}',
              );
            } else {
              state = state.copyWith(
                recipeCode: 'RECIPE-${product!.sku}',
              );
            }
          },
        );
      } else if (product != null) {
         state = state.copyWith(
            recipeCode: 'RECIPE-${product!.sku}',
         );
      }
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refreshMaterials() async {
    final materialsResult = await repository.getMaterials(shopId);
    materialsResult.fold(
      (l) => state = state.copyWith(errorMessage: l.toString()),
      (r) => state = state.copyWith(availableMaterials: r),
    );
  }

  void addItem(Material material) {
    final newItem = RecipeItem(
      id: 0,
      recipeId: state.recipe?.id ?? 0,
      materialId: material.id,
      materialName: material.name,
      materialUnit: material.unit,
      materialSku: material.sku,
      quantity: 1,
      unit: material.unit,
    );
    state = state.copyWith(items: [...state.items, newItem]);
  }

  void removeItem(int index) {
    final newItems = List<RecipeItem>.from(state.items);
    newItems.removeAt(index);
    state = state.copyWith(items: newItems);
  }

  void updateItemQuantity(int index, int quantity) {
    final newItems = List<RecipeItem>.from(state.items);
    newItems[index] = newItems[index].copyWith(quantity: quantity);
    state = state.copyWith(items: newItems);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  Future<bool> saveRecipe() async {
    if (state.items.isEmpty) {
      state = state.copyWith(errorMessage: 'Vui lòng thêm ít nhất một nguyên liệu');
      return false;
    }

    // If product id is 0, we can't save to DB yet. Just return the recipe object.
    if (product == null || product!.id == 0) {
      final recipe = Recipe(
        id: 0,
        productId: 0,
        description: state.description,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: state.items,
      );
      state = state.copyWith(recipe: recipe);
      return true;
    }

    state = state.copyWith(isSaving: true, errorMessage: null);

    final recipe = Recipe(
      id: state.recipe?.id ?? 0,
      productId: product!.id,
      description: state.description,
      createdAt: state.recipe?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      items: state.items,
    );

    final result = state.recipe != null && state.recipe!.id > 0
        ? await repository.updateRecipe(recipe)
        : await repository.createRecipe(recipe);

    return result.fold(
      (l) {
        state = state.copyWith(isSaving: false, errorMessage: l.toString());
        return false;
      },
      (r) {
        state = state.copyWith(isSaving: false, recipe: r);
        return true;
      },
    );
  }
}

final recipeFormNotifierProvider = StateNotifierProvider.family<RecipeFormNotifier, RecipeFormState, (int, Product?, Recipe?)>((ref, params) {
  final repository = ref.watch(productRepositoryProvider);
  return RecipeFormNotifier(
    repository: repository,
    shopId: params.$1,
    product: params.$2,
    initialRecipe: params.$3,
  );
});
