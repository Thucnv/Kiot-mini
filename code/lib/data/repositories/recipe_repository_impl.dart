import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart' hide Recipe, RecipeItem;
import 'package:kiotpro_pos/domain/entities/recipe.dart';
import 'package:kiotpro_pos/domain/repositories/recipe_repository.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final AppDatabase database;

  RecipeRepositoryImpl({required this.database});

  @override
  Future<Either<Failure, Recipe?>> getRecipeByProductId(int productId) async {
    try {
      final recipeData = await (database.select(database.recipes)
        ..where((tbl) => tbl.productId.equals(productId)))
        .getSingleOrNull();

      if (recipeData == null) {
        return Either.right(null);
      }

      final itemsData = await (database.select(database.recipeItems)
        ..where((tbl) => tbl.recipeId.equals(recipeData.id)))
        .get();

      final items = <RecipeItem>[];
      for (final itemData in itemsData) {
        final materialData = await (database.select(database.materials)
          ..where((tbl) => tbl.id.equals(itemData.materialId)))
          .getSingle();

        items.add(RecipeItem(
          id: itemData.id,
          recipeId: itemData.recipeId,
          materialId: itemData.materialId,
          materialName: materialData.name,
          materialUnit: materialData.unit,
          materialSku: materialData.sku,
          quantity: itemData.quantity,
          unit: itemData.unit,
        ));
      }

      final recipe = Recipe(
        id: recipeData.id,
        productId: recipeData.productId,
        description: recipeData.description,
        createdAt: recipeData.createdAt,
        updatedAt: recipeData.updatedAt,
        items: items,
      );

      return Either.right(recipe);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get recipe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Recipe>>> getAllRecipes() async {
    try {
      final recipesData = await database.select(database.recipes).get();

      final recipes = <Recipe>[];
      for (final recipeData in recipesData) {
        final itemsData = await (database.select(database.recipeItems)
          ..where((tbl) => tbl.recipeId.equals(recipeData.id)))
          .get();

        final items = <RecipeItem>[];
        for (final itemData in itemsData) {
          final materialData = await (database.select(database.materials)
            ..where((tbl) => tbl.id.equals(itemData.materialId)))
            .getSingle();

          items.add(RecipeItem(
            id: itemData.id,
            recipeId: itemData.recipeId,
            materialId: itemData.materialId,
            materialName: materialData.name,
            materialUnit: materialData.unit,
            materialSku: materialData.sku,
            quantity: itemData.quantity,
            unit: itemData.unit,
          ));
        }

        recipes.add(Recipe(
          id: recipeData.id,
          productId: recipeData.productId,
          description: recipeData.description,
          createdAt: recipeData.createdAt,
          updatedAt: recipeData.updatedAt,
          items: items,
        ));
      }

      return Either.right(recipes);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get recipes: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> validateRecipeAvailability(int productId, int quantity) async {
    try {
      final recipeResult = await getRecipeByProductId(productId);
      
      return recipeResult.fold(
        (failure) => Either.left(failure),
        (recipe) async {
          if (recipe == null) {
            return Either.right(unit);
          }

          // Check inventory for each material in the recipe
          for (final item in recipe.items) {
            final inventoryResult = await (database.select(database.inventory)
              ..where((tbl) => tbl.itemId.equals(item.materialId) & tbl.itemType.equals('material')))
              .getSingleOrNull();

            if (inventoryResult == null) {
              return Either.left(InventoryFailure(
                'Không tìm thấy tồn kho cho nguyên liệu: ${item.materialName}'
              ));
            }

            final requiredQuantity = item.quantity * quantity;
            if (inventoryResult.quantity < requiredQuantity) {
              return Either.left(InventoryFailure(
                'Không đủ nguyên liệu: ${item.materialName}. '
                'Hiện có: ${inventoryResult.quantity}, Cần: $requiredQuantity'
              ));
            }
          }

          return Either.right(unit);
        },
      );
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to validate recipe: ${e.toString()}'));
    }
  }
}
