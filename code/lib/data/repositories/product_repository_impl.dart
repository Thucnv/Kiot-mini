import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart' hide Material, Product, Recipe, RecipeItem;
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';

class ProductRepositoryImpl implements ProductRepository {
  final AppDatabase database;

  ProductRepositoryImpl({required this.database});

  @override
  Future<Either<Failure, List<Product>>> getProducts(int shopId) async {
    try {
      final query = database.select(database.products);
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final productsData = await query.get();

      // Fetch inventory for products
      final inventoryQuery = database.select(database.inventory)
        ..where((tbl) => tbl.itemType.equals('product'));
      if (shopId > 0) {
        inventoryQuery.where((tbl) => tbl.shopId.equals(shopId));
      }
      final inventoryData = await inventoryQuery.get();
      final inventoryMap = {for (var i in inventoryData) i.itemId: i.quantity};

      final imagesQuery = await database.select(database.productImages).get();
      final imagesMap = <int, List<String>>{};
      for (final image in imagesQuery) {
        imagesMap.putIfAbsent(image.productId, () => []).add(image.imagePath);
      }

      // Build material inventory map for recipe-based effective stock calculation
      final materialInventoryQuery = database.select(database.inventory)
        ..where((tbl) => tbl.itemType.equals('material'));
      if (shopId > 0) {
        materialInventoryQuery.where((tbl) => tbl.shopId.equals(shopId));
      }
      final materialInventoryData = await materialInventoryQuery.get();
      final materialStockMap = {for (var i in materialInventoryData) i.itemId: i.quantity};

      // Build map of productId -> recipe items
      final allRecipes = await database.select(database.recipes).get();
      final recipeIdToProductId = {for (var r in allRecipes) r.id: r.productId};
      final allRecipeItems = await database.select(database.recipeItems).get();
      final productIdToRecipeItems = <int, List<dynamic>>{};
      for (final ri in allRecipeItems) {
        final pid = recipeIdToProductId[ri.recipeId];
        if (pid != null) {
          productIdToRecipeItems.putIfAbsent(pid, () => []).add(ri);
        }
      }

      final products = productsData.map((p) {
        final productStock = inventoryMap[p.id] ?? 0;
        int recipeCapacity = 0;
        final recipeItems = productIdToRecipeItems[p.id];
        if (recipeItems != null && recipeItems.isNotEmpty) {
          recipeCapacity = recipeItems
              .map<int>((ri) {
                final stock = materialStockMap[ri.materialId] ?? 0;
                final qtyPerUnit = ri.quantity as int;
                if (qtyPerUnit <= 0) return 0;
                return stock ~/ qtyPerUnit;
              })
              .reduce((a, b) => a < b ? a : b);
        }
        return Product(
          id: p.id,
          name: p.name,
          sku: p.sku,
          categoryId: p.categoryId,
          groupId: p.groupId,
          price: p.price,
          costPrice: p.costPrice,
          unit: p.unit,
          description: p.description,
          isRecipeRequired: p.isRecipeRequired,
          isActive: p.isActive,
          shopId: p.shopId,
          stock: productStock,
          recipeCapacity: recipeCapacity,
          imagePaths: imagesMap[p.id] ?? [],
          createdAt: p.createdAt,
          updatedAt: p.updatedAt,
        );
      }).toList();

      return Either.right(products);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get products: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Product>> getProductById(int id) async {
    try {
      final productData = await (database.select(database.products)
        ..where((tbl) => tbl.id.equals(id)))
        .getSingle();

      // Fetch inventory for product
      final inventoryData = await (database.select(database.inventory)
            ..where((tbl) => tbl.itemId.equals(id) & tbl.itemType.equals('product')))
          .getSingleOrNull();

      final imagesQuery = await (database.select(database.productImages)
            ..where((tbl) => tbl.productId.equals(id))
            ..orderBy([(t) => OrderingTerm(expression: t.displayOrder)]))
          .get();
      final imagePaths = imagesQuery.map((e) => e.imagePath).toList();

      final product = Product(
        id: productData.id,
        name: productData.name,
        sku: productData.sku,
        categoryId: productData.categoryId,
        groupId: productData.groupId,
        price: productData.price,
        costPrice: productData.costPrice,
        unit: productData.unit,
        description: productData.description,
        isRecipeRequired: productData.isRecipeRequired,
        isActive: productData.isActive,
        shopId: productData.shopId,
        stock: inventoryData?.quantity ?? 0,
        imagePaths: imagePaths,
        createdAt: productData.createdAt,
        updatedAt: productData.updatedAt,
      );

      return Either.right(product);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get product: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Product>>> searchProducts(int shopId, String query) async {
    try {
      final dbQuery = database.select(database.products)..where((tbl) => tbl.isActive.equals(true) & (tbl.name.contains(query) | tbl.sku.contains(query)));
      if (shopId > 0) {
        dbQuery.where((tbl) => tbl.shopId.equals(shopId));
      }
      final productsData = await dbQuery.get();

      // Fetch inventory for products
      final inventoryQuery = database.select(database.inventory)
        ..where((tbl) => tbl.itemType.equals('product'));
      if (shopId > 0) {
        inventoryQuery.where((tbl) => tbl.shopId.equals(shopId));
      }
      final inventoryData = await inventoryQuery.get();
      final inventoryMap = {for (var i in inventoryData) i.itemId: i.quantity};

      final imagesQuery = await database.select(database.productImages).get();
      final imagesMap = <int, List<String>>{};
      for (final image in imagesQuery) {
        imagesMap.putIfAbsent(image.productId, () => []).add(image.imagePath);
      }

      final products = productsData.map((p) => Product(
        id: p.id,
        name: p.name,
        sku: p.sku,
        categoryId: p.categoryId,
        groupId: p.groupId,
        price: p.price,
        costPrice: p.costPrice,
        unit: p.unit,
        description: p.description,
        isRecipeRequired: p.isRecipeRequired,
        isActive: p.isActive,
        shopId: p.shopId,
        stock: inventoryMap[p.id] ?? 0,
        imagePaths: imagesMap[p.id] ?? [],
        createdAt: p.createdAt,
        updatedAt: p.updatedAt,
      )).toList();

      return Either.right(products);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to search products: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Material>>> getMaterials(int shopId) async {
    try {
      final query = database.select(database.materials);
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final materialsData = await query.get();
      
      // Fetch inventory for materials
      final inventoryQuery = database.select(database.inventory)
        ..where((tbl) => tbl.itemType.equals('material'));
      if (shopId > 0) {
        inventoryQuery.where((tbl) => tbl.shopId.equals(shopId));
      }
      final inventoryData = await inventoryQuery.get();
      final inventoryMap = {for (var i in inventoryData) i.itemId: i.quantity};

      final materials = materialsData.map((m) => Material(
        id: m.id,
        name: m.name,
        sku: m.sku,
        unit: m.unit,
        minStockAlert: m.minStockAlert,
        shopId: m.shopId,
        stock: inventoryMap[m.id] ?? 0,
        createdAt: m.createdAt,
        updatedAt: m.updatedAt,
      )).toList();

      return Either.right(materials);
    } catch (e) {
      return Either.left(DatabaseFailure('Không thể lấy danh sách nguyên liệu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Material>> getMaterialById(int id) async {
    try {
      final materialData = await (database.select(database.materials)
        ..where((tbl) => tbl.id.equals(id)))
        .getSingle();

      // Fetch inventory for material
      final inventoryData = await (database.select(database.inventory)
            ..where((tbl) => tbl.itemId.equals(id) & tbl.itemType.equals('material')))
          .getSingleOrNull();

      final material = Material(
        id: materialData.id,
        name: materialData.name,
        sku: materialData.sku,
        unit: materialData.unit,
        minStockAlert: materialData.minStockAlert,
        shopId: materialData.shopId,
        stock: inventoryData?.quantity ?? 0,
        createdAt: materialData.createdAt,
        updatedAt: materialData.updatedAt,
      );

      return Either.right(material);
    } catch (e) {
      return Either.left(DatabaseFailure('Không thể lấy thông tin nguyên liệu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Material>> createMaterial(Material material) async {
    try {
      // Check for duplicate SKU
      final existing = await (database.select(database.materials)
        ..where((tbl) => tbl.sku.equals(material.sku)))
        .getSingleOrNull();
      
      if (existing != null) {
        return Either.left(const ValidationFailure('Mã SKU đã tồn tại'));
      }
      
      final id = await database.into(database.materials).insert(
        MaterialsCompanion(
          name: Value(material.name),
          sku: Value(material.sku),
          unit: Value(material.unit),
          minStockAlert: Value(material.minStockAlert),
          shopId: Value(material.shopId),
          stock: Value(material.stock),
        ),
      );
      return Either.right(material.copyWith(id: id));
    } catch (e) {
      return Either.left(DatabaseFailure('Không thể tạo nguyên liệu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Material>> updateMaterial(Material material) async {
    try {
      await (database.update(database.materials)..where((tbl) => tbl.id.equals(material.id)))
          .write(MaterialsCompanion(
            name: Value(material.name),
            sku: Value(material.sku),
            unit: Value(material.unit),
            minStockAlert: Value(material.minStockAlert),
            shopId: Value(material.shopId),
            updatedAt: Value(DateTime.now()),
          ));
      return Either.right(material);
    } catch (e) {
      return Either.left(DatabaseFailure('Không thể cập nhật nguyên liệu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteMaterial(int id) async {
    try {
      // Check if material is used in any recipe
      final recipeItemsUsing = await (database.select(database.recipeItems)
        ..where((tbl) => tbl.materialId.equals(id)))
        .get();

      if (recipeItemsUsing.isNotEmpty) {
        // Get product names that use this material via recipes
        final recipeIds = recipeItemsUsing.map((e) => e.recipeId).toSet().toList();
        final recipes = await (database.select(database.recipes)
          ..where((tbl) => tbl.id.isIn(recipeIds)))
          .get();
        final productIds = recipes.map((r) => r.productId).toList();
        final products = await (database.select(database.products)
          ..where((tbl) => tbl.id.isIn(productIds)))
          .get();
        final productNames = products.map((p) => p.name).join(', ');

        return Either.left(ValidationFailure(
          'Không thể xóa nguyên liệu vì đang được sử dụng trong công thức của: $productNames'
        ));
      }

      await database.transaction(() async {
        // Delete from inventory
        await (database.delete(database.inventory)
          ..where((tbl) => tbl.itemId.equals(id) & tbl.itemType.equals('material')))
          .go();
        
        // Delete from stockIn
        await (database.delete(database.stockIn)
          ..where((tbl) => tbl.itemId.equals(id) & tbl.itemType.equals('material')))
          .go();

        // Delete the material itself
        await (database.delete(database.materials)..where((tbl) => tbl.id.equals(id))).go();
      });
      return Either.right(null);
    } catch (e) {
      return Either.left(DatabaseFailure('Không thể xóa nguyên liệu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<InventoryItem>>> getInventory(int shopId) async {
    try {
      final query = database.select(database.inventory);
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final inventoryData = await query.get();

      final inventory = inventoryData.map((i) => InventoryItem(
        id: i.id,
        itemId: i.itemId,
        itemType: i.itemType,
        quantity: i.quantity,
        minStockAlert: i.minStockAlert,
        updatedAt: i.updatedAt,
      )).toList();

      return Either.right(inventory);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get inventory: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, InventoryItem>> getInventoryByItemId(int itemId, String itemType) async {
    try {
      final inventoryData = await (database.select(database.inventory)
        ..where((tbl) => tbl.itemId.equals(itemId) & tbl.itemType.equals(itemType)))
        .getSingle();

      final inventory = InventoryItem(
        id: inventoryData.id,
        itemId: inventoryData.itemId,
        itemType: inventoryData.itemType,
        quantity: inventoryData.quantity,
        minStockAlert: inventoryData.minStockAlert,
        updatedAt: inventoryData.updatedAt,
      );

      return Either.right(inventory);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get inventory item: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updateInventory(int shopId, int itemId, String itemType, int quantity) async {
    try {
      // Try to update existing record
      final rowsAffected = await (database.update(database.inventory)
        ..where((tbl) => tbl.itemId.equals(itemId) & tbl.itemType.equals(itemType) & tbl.shopId.equals(shopId)))
        .write(InventoryCompanion(
          quantity: Value(quantity),
          updatedAt: Value(DateTime.now()),
        ));

      // If no existing record, insert a new one
      if (rowsAffected == 0) {
        await database.into(database.inventory).insert(
          InventoryCompanion(
            shopId: Value(shopId),
            itemId: Value(itemId),
            itemType: Value(itemType),
            quantity: Value(quantity),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      return Either.right(unit);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to update inventory: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Product>> createProduct(Product product) async {
    try {
      final id = await database.into(database.products).insert(
        ProductsCompanion(
          name: Value(product.name),
          sku: Value(product.sku),
          categoryId: Value(product.categoryId),
          groupId: Value(product.groupId),
          price: Value(product.price),
          costPrice: Value(product.costPrice),
          unit: Value(product.unit),
          description: Value(product.description),
          isRecipeRequired: Value(product.isRecipeRequired),
          isActive: Value(product.isActive),
          shopId: Value(product.shopId),
          stock: Value(product.stock),
        ),
      );
      
      // Initialize inventory if stock is provided
      if (product.stock > 0) {
        await database.into(database.inventory).insert(
          InventoryCompanion(
            shopId: Value(product.shopId),
            itemId: Value(id),
            itemType: const Value('product'),
            quantity: Value(product.stock),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
      
      // Insert images
      for (int i = 0; i < product.imagePaths.length; i++) {
        await database.into(database.productImages).insert(
          ProductImagesCompanion(
            productId: Value(id),
            imagePath: Value(product.imagePaths[i]),
            displayOrder: Value(i),
          ),
        );
      }
      
      return Either.right(product.copyWith(id: id));
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to create product: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Product>> updateProduct(Product product) async {
    try {
      await (database.update(database.products)..where((tbl) => tbl.id.equals(product.id)))
          .write(ProductsCompanion(
            name: Value(product.name),
            sku: Value(product.sku),
            categoryId: Value(product.categoryId),
            groupId: Value(product.groupId),
            price: Value(product.price),
            costPrice: Value(product.costPrice),
            unit: Value(product.unit),
            description: Value(product.description),
            isRecipeRequired: Value(product.isRecipeRequired),
            isActive: Value(product.isActive),
            shopId: Value(product.shopId),
            updatedAt: Value(DateTime.now()),
          ));
      
      // Update images
      await (database.delete(database.productImages)..where((tbl) => tbl.productId.equals(product.id))).go();
      for (int i = 0; i < product.imagePaths.length; i++) {
        await database.into(database.productImages).insert(
          ProductImagesCompanion(
            productId: Value(product.id),
            imagePath: Value(product.imagePaths[i]),
            displayOrder: Value(i),
          ),
        );
      }

      return Either.right(product);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to update product: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(int id) async {
    try {
      await (database.delete(database.products)..where((tbl) => tbl.id.equals(id))).go();
      return Either.right(null);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to delete product: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> isSkuExists(String sku) async {
    try {
      final query = database.select(database.products)..where((tbl) => tbl.sku.equals(sku));
      final product = await query.getSingleOrNull();
      return Either.right(product != null);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to check SKU existence: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> isMaterialSkuExists(String sku) async {
    try {
      final query = database.select(database.materials)..where((tbl) => tbl.sku.equals(sku));
      final material = await query.getSingleOrNull();
      return Either.right(material != null);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to check Material SKU existence: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Recipe?>> getRecipeByProductId(int productId) async {
    try {
      final recipeData = await (database.select(database.recipes)..where((tbl) => tbl.productId.equals(productId))).getSingleOrNull();
      if (recipeData == null) return Either<Failure, Recipe?>.right(null);

      final itemsData = await (database.select(database.recipeItems)..where((tbl) => tbl.recipeId.equals(recipeData.id))).get();
      
      // We need to fetch material details for names/units
      final materials = await getMaterials(0); // Fetch all to join manually or do multiple queries
      final materialMap = materials.fold<Map<int, Material>>(
        (l) => {},
        (mList) => {for (var m in mList) m.id: m},
      );

      final items = itemsData.map((i) {
        final mat = materialMap[i.materialId];
        return RecipeItem(
          id: i.id,
          recipeId: i.recipeId,
          materialId: i.materialId,
          materialName: mat?.name ?? 'Nguyên liệu không xác định',
          materialUnit: mat?.unit ?? '',
          materialSku: mat?.sku ?? '',
          quantity: i.quantity,
          unit: i.unit,
        );
      }).toList();

      return Either<Failure, Recipe?>.right(Recipe(
        id: recipeData.id,
        productId: recipeData.productId,
        description: recipeData.description,
        createdAt: recipeData.createdAt,
        updatedAt: recipeData.updatedAt,
        items: items,
      ));
    } catch (e) {
      return Either<Failure, Recipe?>.left(DatabaseFailure('Failed to get recipe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Recipe>> createRecipe(Recipe recipe) async {
    try {
      return await database.transaction(() async {
        final id = await database.into(database.recipes).insert(
          RecipesCompanion(
            productId: Value(recipe.productId),
            description: Value(recipe.description),
          ),
        );

        for (final item in recipe.items) {
          await database.into(database.recipeItems).insert(
            RecipeItemsCompanion(
              recipeId: Value(id),
              materialId: Value(item.materialId),
              quantity: Value(item.quantity),
              unit: Value(item.unit),
            ),
          );
        }

        final createdRecipeResult = await getRecipeByProductId(recipe.productId);
        return createdRecipeResult.fold(
          (f) => Either<Failure, Recipe>.left(f),
          (r) => Either<Failure, Recipe>.right(r!),
        );
      });
    } catch (e) {
      return Either<Failure, Recipe>.left(DatabaseFailure('Failed to create recipe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Recipe>> updateRecipe(Recipe recipe) async {
    try {
      return await database.transaction(() async {
        await (database.update(database.recipes)..where((tbl) => tbl.id.equals(recipe.id))).write(
          RecipesCompanion(
            description: Value(recipe.description),
            updatedAt: Value(DateTime.now()),
          ),
        );

        // Delete old items and insert new ones
        await (database.delete(database.recipeItems)..where((tbl) => tbl.recipeId.equals(recipe.id))).go();

        for (final item in recipe.items) {
          await database.into(database.recipeItems).insert(
            RecipeItemsCompanion(
              recipeId: Value(recipe.id),
              materialId: Value(item.materialId),
              quantity: Value(item.quantity),
              unit: Value(item.unit),
            ),
          );
        }

        final updatedRecipeResult = await getRecipeByProductId(recipe.productId);
        return updatedRecipeResult.fold(
          (f) => Either<Failure, Recipe>.left(f),
          (r) => Either<Failure, Recipe>.right(r!),
        );
      });
    } catch (e) {
      return Either<Failure, Recipe>.left(DatabaseFailure('Failed to update recipe: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteRecipe(int id) async {
    try {
      await (database.delete(database.recipes)..where((tbl) => tbl.id.equals(id))).go();
      return Either<Failure, void>.right(null);
    } catch (e) {
      return Either<Failure, void>.left(DatabaseFailure('Failed to delete recipe: ${e.toString()}'));
    }
  }
}
