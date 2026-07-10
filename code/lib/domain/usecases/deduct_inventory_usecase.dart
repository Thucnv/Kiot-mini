import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/repositories/recipe_repository.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';

class DeductInventoryUseCase {
  final RecipeRepository recipeRepository;
  final ProductRepository productRepository;

  DeductInventoryUseCase({
    required this.recipeRepository,
    required this.productRepository,
  });

  Future<Either<Failure, Unit>> call(Order order) async {
    try {
      // Process each order item
      for (final item in order.items) {
        // Get recipe for the product
        final recipeResult = await recipeRepository.getRecipeByProductId(item.productId);

        final Failure? recipeFailure = await recipeResult.fold(
          (failure) async => failure,
          (recipe) async {
            if (recipe == null) {
              return null;
            }

            // Deduct inventory for each material in the recipe
            for (final recipeItem in recipe.items) {
              final requiredQuantity = recipeItem.quantity * item.quantity;

              // Get current inventory
              final inventoryResult = await productRepository.getInventoryByItemId(
                recipeItem.materialId,
                'material',
              );

              final Failure? inventoryFailure = await inventoryResult.fold(
                (failure) async => failure,
                (inventory) async {
                  final newQuantity = inventory.quantity - requiredQuantity;

                  if (newQuantity < 0) {
                    return InventoryFailure(
                      'Không đủ nguyên liệu: ${recipeItem.materialName}. '
                      'Hiện có: ${inventory.quantity}, Cần: $requiredQuantity',
                    );
                  }

                  final updateResult = await productRepository.updateInventory(
                    order.shopId,
                    recipeItem.materialId,
                    'material',
                    newQuantity,
                  );

                  return updateResult.fold(
                    (failure) => failure,
                    (_) => null,
                  );
                },
              );

              if (inventoryFailure != null) {
                return inventoryFailure;
              }
            }

            return null;
          },
        );

        if (recipeFailure != null) {
          return Either.left(recipeFailure);
        }
      }

      return Either.right(unit);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to deduct inventory: ${e.toString()}'));
    }
  }
}
