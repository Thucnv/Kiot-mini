import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';

abstract class ProductRepository {
  Future<Either<Failure, List<Product>>> getProducts(int shopId);
  Future<Either<Failure, Product>> getProductById(int id);
  Future<Either<Failure, List<Product>>> searchProducts(int shopId, String query);
  Future<Either<Failure, Product>> createProduct(Product product);
  Future<Either<Failure, Product>> updateProduct(Product product);
  Future<Either<Failure, void>> deleteProduct(int id);
  Future<Either<Failure, bool>> isSkuExists(String sku);
  Future<Either<Failure, List<Material>>> getMaterials(int shopId);
  Future<Either<Failure, Material>> getMaterialById(int id);
  Future<Either<Failure, Material>> createMaterial(Material material);
  Future<Either<Failure, Material>> updateMaterial(Material material);
  Future<Either<Failure, void>> deleteMaterial(int id);
  Future<Either<Failure, bool>> isMaterialSkuExists(String sku);
  Future<Either<Failure, List<InventoryItem>>> getInventory(int shopId);
  Future<Either<Failure, InventoryItem>> getInventoryByItemId(int itemId, String itemType);
  Future<Either<Failure, Unit>> updateInventory(int shopId, int itemId, String itemType, int quantity);
  
  // Recipe methods
  Future<Either<Failure, Recipe?>> getRecipeByProductId(int productId);
  Future<Either<Failure, Recipe>> createRecipe(Recipe recipe);
  Future<Either<Failure, Recipe>> updateRecipe(Recipe recipe);
  Future<Either<Failure, void>> deleteRecipe(int id);
}
