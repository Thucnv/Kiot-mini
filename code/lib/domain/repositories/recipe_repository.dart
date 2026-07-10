import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';

abstract class RecipeRepository {
  Future<Either<Failure, Recipe?>> getRecipeByProductId(int productId);
  Future<Either<Failure, List<Recipe>>> getAllRecipes();
  Future<Either<Failure, Unit>> validateRecipeAvailability(int productId, int quantity);
}
