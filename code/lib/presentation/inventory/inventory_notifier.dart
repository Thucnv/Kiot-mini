import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/entities/product.dart' as ent;
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';
import 'package:kiotpro_pos/domain/repositories/import_receipt_repository.dart';
import 'package:kiotpro_pos/presentation/inventory/inventory_state.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';

class InventoryNotifier extends StateNotifier<InventoryState> {
  final ProductRepository _productRepository;
  final ImportReceiptRepository _importReceiptRepository;
  final int _shopId;

  InventoryNotifier({
    required ProductRepository productRepository,
    required ImportReceiptRepository importReceiptRepository,
    required int shopId,
  })  : _productRepository = productRepository,
        _importReceiptRepository = importReceiptRepository,
        _shopId = shopId,
        super(const InventoryState()) {
    loadInventorySummary();
  }

  Future<void> loadInventorySummary() async {
    state = state.copyWith(isLoading: true);
    
    try {
      // Load materials
      final materialsResult = await _productRepository.getMaterials(_shopId);
      final materials = materialsResult.fold(
        (l) => <ent.Material>[],
        (r) => r,
      );
      
      // Load products
      final productsResult = await _productRepository.getProducts(_shopId);
      final products = productsResult.fold(
        (l) => <ent.Product>[],
        (r) => r,
      );
      
      // Load inventory data
      final inventoryResult = await _productRepository.getInventory(_shopId);
      final inventory = inventoryResult.fold(
        (l) => <ent.InventoryItem>[],
        (r) => r,
      );
      
      // Calculate summary metrics
      final totalMaterials = materials.length;
      final totalProducts = products.length;
      
      int runningLowItems = 0;
      for (final inv in inventory) {
        if (inv.quantity <= inv.minStockAlert && inv.quantity > 0) {
          runningLowItems++;
        }
      }
      
      // Calculate imports this month
      final now = DateTime.now();
      final firstDayOfMonth = DateTime(now.year, now.month, 1);
      final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
      
      final importReceiptsResult = await _importReceiptRepository.getImportReceiptsByDateRange(
        _shopId,
        firstDayOfMonth,
        lastDayOfMonth,
      );
      final importsThisMonth = importReceiptsResult.fold(
        (l) => 0,
        (r) => r.length,
      );
      
      // Calculate inventory value
      int inventoryValue = 0;
      for (final inv in inventory) {
        if (inv.itemType == 'material') {
          inventoryValue += (inv.quantity * 1000).toInt(); // Placeholder/average cost price for materials
        } else if (inv.itemType == 'product') {
          final prod = products.firstWhere(
            (p) => p.id == inv.itemId,
            orElse: () => ent.Product(
              id: 0,
              name: '',
              sku: '',
              price: 0,
              costPrice: 0,
              createdAt: DateTime.now(),
              updatedAt: DateTime.now(),
            ),
          );
          inventoryValue += (inv.quantity * prod.costPrice).toInt();
        }
      }
      
      state = state.copyWith(
        materials: materials,
        products: products,
        totalMaterials: totalMaterials,
        totalProducts: totalProducts,
        runningLowItems: runningLowItems,
        importsThisMonth: importsThisMonth,
        inventoryValue: inventoryValue,
        isLoading: false,
      );
    } catch (e, st) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load inventory summary: $e',
      );
    }
  }

  Future<void> refresh() async {
    await loadInventorySummary();
  }
}

final inventoryNotifierProvider = StateNotifierProvider.family<InventoryNotifier, InventoryState, int>((ref, shopId) {
  final productRepository = ref.watch(productRepositoryProvider);
  final importReceiptRepository = ref.watch(importReceiptRepositoryProvider);
  return InventoryNotifier(
    productRepository: productRepository,
    importReceiptRepository: importReceiptRepository,
    shopId: shopId,
  );
});
