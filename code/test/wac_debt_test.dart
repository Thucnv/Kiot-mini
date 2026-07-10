import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:kiotpro_pos/data/repositories/import_receipt_repository_impl.dart';
import 'package:kiotpro_pos/data/repositories/order_repository_impl.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart' as ent;
import 'package:kiotpro_pos/domain/entities/order.dart' as ent_ord;

void main() {
  late AppDatabase database;
  late ImportReceiptRepositoryImpl importRepo;
  late OrderRepositoryImpl orderRepo;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    importRepo = ImportReceiptRepositoryImpl(database: database);
    orderRepo = OrderRepositoryImpl(database: database);
  });

  tearDown(() async {
    await database.close();
  });

  group('WAC and Snapshot tests', () {
    test('Weighted Average Cost calculation for products and materials', () async {
      // 1. Insert product
      final productId = await database.into(database.products).insert(
        ProductsCompanion.insert(
          name: 'Ca phe Sua',
          sku: 'CFS01',
          price: 25000,
          costPrice: const Value(5000), // initial cost price
          stock: const Value(0),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // 2. Create import receipt with quantity 10, cost 8000
      final receipt = ent.ImportReceipt(
        id: 0,
        shopId: 1,
        receiptCode: '',
        supplier: 'NCC A',
        note: 'Import 1',
        totalAmount: 80000,
        status: 'completed',
        receiptDate: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: [
          ent.ImportReceiptItem(
            id: 0,
            receiptId: 0,
            itemId: productId,
            itemType: 'product',
            quantity: 10,
            originalQuantity: 10,
            costPrice: 8000,
            subtotal: 80000,
            unit: 'Ly',
            createdAt: DateTime.now(),
          ),
        ],
      );

      await importRepo.createImportReceipt(receipt, 1);

      // Verify WAC calculation: (0 * 5000 + 10 * 8000) / 10 = 8000
      var product = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(productId)))
          .getSingle();
      expect(product.costPrice, 8000);
      expect(product.stock, 10);

      // 3. Create another import receipt with quantity 5, cost 11000
      final receipt2 = ent.ImportReceipt(
        id: 0,
        shopId: 1,
        receiptCode: '',
        supplier: 'NCC A',
        note: 'Import 2',
        totalAmount: 55000,
        status: 'completed',
        receiptDate: DateTime.now(),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: [
          ent.ImportReceiptItem(
            id: 0,
            receiptId: 0,
            itemId: productId,
            itemType: 'product',
            quantity: 5,
            originalQuantity: 5,
            costPrice: 11000,
            subtotal: 55000,
            unit: 'Ly',
            createdAt: DateTime.now(),
          ),
        ],
      );

      await importRepo.createImportReceipt(receipt2, 1);

      // Verify WAC calculation: (10 * 8000 + 5 * 11000) / (10 + 5) = 135000 / 15 = 9000
      product = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(productId)))
          .getSingle();
      expect(product.costPrice, 9000);
      expect(product.stock, 15);
    });

    test('Snapshot costPriceAtSale on order creation for recipe and regular products', () async {
      // 1. Create a material with costPrice 2000
      final matId = await database.into(database.materials).insert(
        MaterialsCompanion.insert(
          name: 'Sua dac',
          sku: 'SD01',
          unit: 'g',
          stock: const Value(100),
          costPrice: const Value(2000),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // Create an inventory item for the material
      await database.into(database.inventory).insert(
        InventoryCompanion.insert(
          shopId: const Value(1),
          itemId: matId,
          itemType: 'material',
          quantity: const Value(100),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // 2. Create a recipe product that requires the recipe
      final recipeProductId = await database.into(database.products).insert(
        ProductsCompanion.insert(
          name: 'Bac xiu',
          sku: 'BX01',
          price: 30000,
          isRecipeRequired: const Value(true),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // Create recipe and recipe item linking to material with qty 2
      final recipeId = await database.into(database.recipes).insert(
        RecipesCompanion.insert(
          productId: recipeProductId,
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await database.into(database.recipeItems).insert(
        RecipeItemsCompanion.insert(
          recipeId: recipeId,
          materialId: matId,
          quantity: 2,
          unit: 'g',
        ),
      );

      // 3. Create a regular product with costPrice 5000
      final regProductId = await database.into(database.products).insert(
        ProductsCompanion.insert(
          name: 'Tra dao',
          sku: 'TD01',
          price: 20000,
          costPrice: const Value(5000),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      // 4. Create an order with both items
      final order = ent_ord.Order(
        id: 0,
        shopId: 1,
        customerName: 'Khach A',
        customerPhone: '0987654321',
        totalAmount: 50000,
        discount: 0,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: [
          ent_ord.OrderItem(
            id: 0,
            orderId: 0,
            productId: recipeProductId,
            productName: 'Bac xiu',
            productSku: 'BX01',
            quantity: 1,
            unitPrice: 30000,
            subtotal: 30000,
            createdAt: DateTime.now(),
          ),
          ent_ord.OrderItem(
            id: 0,
            orderId: 0,
            productId: regProductId,
            productName: 'Tra dao',
            productSku: 'TD01',
            quantity: 1,
            unitPrice: 20000,
            subtotal: 20000,
            createdAt: DateTime.now(),
          ),
        ],
      );

      final result = await orderRepo.createOrder(order, 1);
      final createdOrder = result.fold((l) => throw Exception(l.message), (r) => r);

      // Verify snapshots
      // Regular product should snapshot regProduct.costPrice = 5000
      // Recipe product should snapshot totalRecipeCost: recipe_item.quantity * material.costPrice = 2 * 2000 = 4000
      
      final savedItemsResult = await orderRepo.getOrderById(createdOrder.id);
      final savedItems = savedItemsResult.fold((l) => throw Exception(l.message), (r) => r.items);
      
      final recipeItemSaved = savedItems.firstWhere((i) => i.productId == recipeProductId);
      final regItemSaved = savedItems.firstWhere((i) => i.productId == regProductId);

      expect(regItemSaved.costPriceAtSale, 5000);
      expect(recipeItemSaved.costPriceAtSale, 4000);
    });
  });
}
