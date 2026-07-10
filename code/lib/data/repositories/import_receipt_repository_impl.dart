import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart' as ent;
import 'package:kiotpro_pos/domain/entities/supplier.dart' as ent_sup;
import 'package:kiotpro_pos/domain/repositories/import_receipt_repository.dart';
import 'package:drift/drift.dart';
import 'package:intl/intl.dart';

class ImportReceiptRepositoryImpl implements ImportReceiptRepository {
  final AppDatabase database;

  ImportReceiptRepositoryImpl({required this.database});

  Future<List<ent.ImportReceiptItem>> _populateItemDetails(List<ImportReceiptItem> items) async {
    final result = <ent.ImportReceiptItem>[];
    for (final item in items) {
      String? name;
      String? sku;
      if (item.itemType == 'material') {
        final mat = await (database.select(database.materials)
              ..where((tbl) => tbl.id.equals(item.itemId)))
            .getSingleOrNull();
        name = mat?.name;
        sku = mat?.sku;
      } else if (item.itemType == 'product') {
        final prod = await (database.select(database.products)
              ..where((tbl) => tbl.id.equals(item.itemId)))
            .getSingleOrNull();
        name = prod?.name;
        sku = prod?.sku;
      }
      result.add(_convertToDomainItem(item).copyWith(itemName: name, itemSku: sku));
    }
    return result;
  }

  @override
  Future<Either<Failure, ent.ImportReceipt>> createImportReceipt(ent.ImportReceipt receipt, int shopId) async {
    try {
      // Generate receipt code
      final existingReceipts = await (database.select(database.importReceipts)
            ..where((tbl) => tbl.shopId.equals(shopId))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.id)])
            ..limit(1))
          .get();
      
      final nextId = existingReceipts.isEmpty ? 1 : existingReceipts.first.id + 1;
      final receiptCode = 'PN${nextId.toString().padLeft(5, '0')}';
      
      // Create receipt
      final receiptCompanion = ImportReceiptsCompanion.insert(
        shopId: Value(shopId),
        receiptCode: receiptCode,
        supplier: Value(receipt.supplier),
        note: Value(receipt.note),
        totalAmount: Value(receipt.totalAmount),
        status: Value(receipt.status),
        receiptDate: Value(receipt.receiptDate),
        updatedAt: Value(DateTime.now()),
      );
      
      final receiptId = await database.into(database.importReceipts).insert(receiptCompanion);
      
      // Create receipt items
      for (final item in receipt.items) {
        final itemCompanion = ImportReceiptItemsCompanion.insert(
          receiptId: receiptId,
          itemId: item.itemId,
          itemType: item.itemType,
          quantity: item.quantity,
          originalQuantity: item.originalQuantity,
          costPrice: item.costPrice,
          subtotal: item.subtotal,
          unit: item.unit,
          createdAt: Value(DateTime.now()),
        );
        await database.into(database.importReceiptItems).insert(itemCompanion);
        
        // Update inventory
        final existingInventory = await (database.select(database.inventory)
              ..where((tbl) => tbl.itemId.equals(item.itemId) & tbl.itemType.equals(item.itemType) & tbl.shopId.equals(shopId)))
              .getSingleOrNull();
        
        if (existingInventory != null) {
          await (database.update(database.inventory)
              ..where((tbl) => tbl.id.equals(existingInventory.id)))
              .write(InventoryCompanion(
                quantity: Value(existingInventory.quantity + item.quantity),
                updatedAt: Value(DateTime.now()),
              ));
        } else {
          await database.into(database.inventory).insert(InventoryCompanion.insert(
            shopId: Value(shopId),
            itemId: item.itemId,
            itemType: item.itemType,
            quantity: Value(item.quantity),
            updatedAt: Value(DateTime.now()),
          ));
        }
        
        // Update Product/Material stock and WAC costPrice field
        await _updateWeightedAverageCost(item.itemId, item.itemType, item.quantity, item.costPrice);
      }
      
      // Fetch the complete receipt
      final createdReceipt = await getImportReceiptById(receiptId);
      return createdReceipt.fold(
        (l) => Either.left(l),
        (r) => r != null ? Either.right(r) : Either.left(const Failure('Failed to create import receipt')),
      );
    } catch (e) {
      return Either.left(Failure('Failed to create import receipt: $e'));
    }
  }

  @override
  Future<Either<Failure, ent.ImportReceipt>> updateImportReceipt(ent.ImportReceipt receipt) async {
    try {
      await (database.update(database.importReceipts)
          ..where((tbl) => tbl.id.equals(receipt.id)))
          .write(ImportReceiptsCompanion(
            supplier: Value(receipt.supplier),
            note: Value(receipt.note),
            totalAmount: Value(receipt.totalAmount),
            status: Value(receipt.status),
            updatedAt: Value(DateTime.now()),
          ));
      
      final updatedReceipt = await getImportReceiptById(receipt.id);
      return updatedReceipt.fold(
        (l) => Either.left(l),
        (r) => r != null ? Either.right(r) : Either.left(const Failure('Failed to update import receipt')),
      );
    } catch (e) {
      return Either.left(Failure('Failed to update import receipt: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ent.ImportReceipt>>> getImportReceipts(int shopId) async {
    try {
      final receipts = await (database.select(database.importReceipts)
            ..where((tbl) => tbl.shopId.equals(shopId))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
          .get();
      
      final result = <ent.ImportReceipt>[];
      for (final receipt in receipts) {
        final items = await (database.select(database.importReceiptItems)
              ..where((tbl) => tbl.receiptId.equals(receipt.id)))
            .get();
        final domainItems = await _populateItemDetails(items);
        result.add(_convertToDomainReceipt(receipt, items).copyWith(items: domainItems));
      }
      
      return Either.right(result);
    } catch (e) {
      return Either.left(Failure('Failed to get import receipts: $e'));
    }
  }

  @override
  Future<Either<Failure, ent.ImportReceipt?>> getImportReceiptById(int id) async {
    try {
      final receipt = await (database.select(database.importReceipts)
            ..where((tbl) => tbl.id.equals(id)))
          .getSingleOrNull();
      
      if (receipt == null) return Either.right(null);
      
      final items = await (database.select(database.importReceiptItems)
            ..where((tbl) => tbl.receiptId.equals(id)))
          .get();
      final domainItems = await _populateItemDetails(items);
      
      return Either.right(_convertToDomainReceipt(receipt, items).copyWith(items: domainItems));
    } catch (e) {
      return Either.left(Failure('Failed to get import receipt: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteImportReceipt(int id) async {
    try {
      await (database.delete(database.importReceipts)
          ..where((tbl) => tbl.id.equals(id)))
          .go();
      return Either.right(unit);
    } catch (e) {
      return Either.left(Failure('Failed to delete import receipt: $e'));
    }
  }

  @override
  Future<Either<Failure, ent.ImportReceipt>> partiallyCancelImportReceipt(
    int receiptId,
    List<ent.ImportReceiptItem> itemsToCancel,
    String? reason,
  ) async {
    try {
      // Update inventory for cancelled items
      final receipt = await getImportReceiptById(receiptId);
      final receiptData = receipt.fold(
        (l) => null,
        (r) => r,
      );
      
      if (receiptData == null) return Either.left(const Failure('Failed to get receipt'));
      
      final shopId = receiptData.shopId ?? 0;
      double totalCancelledValue = 0.0;
      
      for (final item in itemsToCancel) {
        try {
          final originalItem = await (database.select(database.importReceiptItems)
                ..where((tbl) => tbl.receiptId.equals(receiptId) & tbl.itemId.equals(item.itemId) & tbl.itemType.equals(item.itemType)))
                .getSingleOrNull();
          
          if (originalItem != null) {
            final existingInventory = await (database.select(database.inventory)
                  ..where((tbl) => tbl.itemId.equals(item.itemId) & tbl.itemType.equals(item.itemType) & tbl.shopId.equals(shopId)))
                  .getSingleOrNull();
            
            if (existingInventory != null) {
              final newQuantity = existingInventory.quantity - item.quantity;
              await (database.update(database.inventory)
                  ..where((tbl) => tbl.id.equals(existingInventory.id)))
                  .write(InventoryCompanion(
                    quantity: Value(newQuantity),
                    updatedAt: Value(DateTime.now()),
                  ));
            }
            
            // Update Product/Material stock field
            if (item.itemType == 'product') {
              final existingProduct = await (database.select(database.products)
                    ..where((tbl) => tbl.id.equals(item.itemId)))
                  .getSingleOrNull();
              if (existingProduct != null) {
                final newStock = (existingProduct.stock - item.quantity).clamp(0, existingProduct.stock);
                await (database.update(database.products)
                    ..where((tbl) => tbl.id.equals(item.itemId)))
                    .write(ProductsCompanion(
                      stock: Value(newStock),
                      updatedAt: Value(DateTime.now()),
                    ));
              }
            } else if (item.itemType == 'material') {
              final existingMaterial = await (database.select(database.materials)
                    ..where((tbl) => tbl.id.equals(item.itemId)))
                  .getSingleOrNull();
              if (existingMaterial != null) {
                final newStock = (existingMaterial.stock - item.quantity).clamp(0, existingMaterial.stock);
                await (database.update(database.materials)
                    ..where((tbl) => tbl.id.equals(item.itemId)))
                    .write(MaterialsCompanion(
                      stock: Value(newStock),
                      updatedAt: Value(DateTime.now()),
                    ));
              }
            }
            
            // Update receipt item quantity in database to the remaining quantity
            final remainingQty = (originalItem.quantity - item.quantity).clamp(0, originalItem.quantity);
            await (database.update(database.importReceiptItems)
                ..where((tbl) => tbl.id.equals(originalItem.id)))
                .write(ImportReceiptItemsCompanion(
                  quantity: Value(remainingQty),
                ));
                
            totalCancelledValue += item.quantity * item.costPrice;
          }
        } catch (e) {
          return Either.left(Failure('Lỗi khi hủy mặt hàng ${item.itemName}: $e'));
        }
      }
      
      final newTotal = (receiptData.totalAmount - totalCancelledValue.toInt()).clamp(0, receiptData.totalAmount);
      
      String? updatedNote = receiptData.note;
      final displayTime = DateFormat('HH:mm dd/MM/yyyy').format(DateTime.now());
      final displayReason = (reason != null && reason.trim().isNotEmpty && reason.trim().toLowerCase() != 'n/a') ? reason : 'N/A';
      final cancellationLog = '\n[Hủy một phần - $displayTime]: $displayReason';
      updatedNote = (updatedNote != null) ? '$updatedNote$cancellationLog' : cancellationLog;
      
      // Check if all items are cancelled
      final allItems = await (database.select(database.importReceiptItems)
            ..where((tbl) => tbl.receiptId.equals(receiptId)))
          .get();
      final allCancelled = allItems.every((item) => item.quantity == 0);
      
      // Update receipt status based on whether all items are cancelled
      final newStatus = allCancelled ? 'cancelled' : 'partial_cancelled';
      await (database.update(database.importReceipts)
          ..where((tbl) => tbl.id.equals(receiptId)))
          .write(ImportReceiptsCompanion(
            status: Value(newStatus),
            totalAmount: Value(newTotal),
            note: Value(updatedNote),
            updatedAt: Value(DateTime.now()),
          ));
      
      final updatedReceipt = await getImportReceiptById(receiptId);
      return updatedReceipt.fold(
        (l) => Either.left(l),
        (r) => r != null ? Either.right(r) : Either.left(const Failure('Failed to partially cancel import receipt')),
      );
    } catch (e) {
      return Either.left(Failure('Failed to partially cancel import receipt: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ent.ImportReceipt>>> getImportReceiptsByDateRange(int shopId, DateTime startDate, DateTime endDate) async {
    try {
      final receipts = await (database.select(database.importReceipts)
            ..where((tbl) => tbl.shopId.equals(shopId) & tbl.receiptDate.isBetweenValues(startDate, endDate))
            ..orderBy([(tbl) => OrderingTerm.desc(tbl.createdAt)]))
          .get();
      
      final result = <ent.ImportReceipt>[];
      for (final receipt in receipts) {
        final items = await (database.select(database.importReceiptItems)
              ..where((tbl) => tbl.receiptId.equals(receipt.id)))
            .get();
        final domainItems = await _populateItemDetails(items);
        
        result.add(_convertToDomainReceipt(receipt, items).copyWith(items: domainItems));
      }
      
      return Either.right(result);
    } catch (e) {
      return Either.left(Failure('Failed to get import receipts by date range: $e'));
    }
  }

  // Supplier methods
  @override
  Future<Either<Failure, List<ent_sup.Supplier>>> getSuppliers(int shopId) async {
    try {
      final query = database.select(database.suppliers);
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final suppliersData = await query.get();
      final suppliers = suppliersData.map((s) => ent_sup.Supplier(
        id: s.id,
        shopId: s.shopId,
        name: s.name,
        phone: s.phone,
        address: s.address,
        createdAt: s.createdAt,
        updatedAt: s.updatedAt,
      )).toList();
      return Either.right(suppliers);
    } catch (e) {
      return Either.left(Failure('Failed to get suppliers: $e'));
    }
  }

  @override
  Future<Either<Failure, ent_sup.Supplier>> createSupplier(ent_sup.Supplier supplier) async {
    try {
      final id = await database.into(database.suppliers).insert(
        SuppliersCompanion.insert(
          shopId: Value(supplier.shopId),
          name: supplier.name,
          phone: supplier.phone,
          address: Value(supplier.address),
          createdAt: Value(DateTime.now()),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return Either.right(supplier.copyWith(id: id));
    } catch (e) {
      return Either.left(Failure('Failed to create supplier: $e'));
    }
  }

  Future<void> _updateWeightedAverageCost(int itemId, String itemType, int importQty, int importCost) async {
    if (itemType == 'product') {
      final existingProduct = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(itemId)))
          .getSingleOrNull();
      if (existingProduct != null) {
        final currentStock = existingProduct.stock;
        final currentAvgCost = existingProduct.costPrice;
        final totalQty = currentStock + importQty;
        final newAvgCost = totalQty <= 0 ? importCost : ((currentStock * currentAvgCost) + (importQty * importCost)) ~/ totalQty;

        await (database.update(database.products)
              ..where((tbl) => tbl.id.equals(itemId)))
            .write(ProductsCompanion(
              stock: Value(totalQty),
              costPrice: Value(newAvgCost),
              updatedAt: Value(DateTime.now()),
            ));
      }
    } else if (itemType == 'material') {
      final existingMaterial = await (database.select(database.materials)
            ..where((tbl) => tbl.id.equals(itemId)))
          .getSingleOrNull();
      if (existingMaterial != null) {
        final currentStock = existingMaterial.stock;
        final currentAvgCost = existingMaterial.costPrice;
        final totalQty = currentStock + importQty;
        final newAvgCost = totalQty <= 0 ? importCost : ((currentStock * currentAvgCost) + (importQty * importCost)) ~/ totalQty;

        await (database.update(database.materials)
              ..where((tbl) => tbl.id.equals(itemId)))
            .write(MaterialsCompanion(
              stock: Value(totalQty),
              costPrice: Value(newAvgCost),
              updatedAt: Value(DateTime.now()),
            ));
      }
    }
  }
}

ent.ImportReceipt _convertToDomainReceipt(ImportReceipt receiptData, List<ImportReceiptItem> itemsData) {
  return ent.ImportReceipt(
    id: receiptData.id,
    shopId: receiptData.shopId,
    receiptCode: receiptData.receiptCode,
    supplier: receiptData.supplier,
    note: receiptData.note,
    totalAmount: receiptData.totalAmount,
    status: receiptData.status,
    receiptDate: receiptData.receiptDate,
    createdAt: receiptData.createdAt,
    updatedAt: receiptData.updatedAt,
    items: itemsData.map((item) => _convertToDomainItem(item)).toList(),
  );
}

ent.ImportReceiptItem _convertToDomainItem(ImportReceiptItem itemData) {
  return ent.ImportReceiptItem(
    id: itemData.id,
    receiptId: itemData.receiptId,
    itemId: itemData.itemId,
    itemType: itemData.itemType,
    quantity: itemData.quantity,
    originalQuantity: itemData.originalQuantity,
    costPrice: itemData.costPrice,
    subtotal: itemData.subtotal,
    unit: itemData.unit,
    createdAt: itemData.createdAt,
  );
}
