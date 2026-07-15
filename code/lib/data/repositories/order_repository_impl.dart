import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart' hide Order, OrderItem;
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/repositories/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final AppDatabase database;

  OrderRepositoryImpl({required this.database});

  @override
  Future<Either<Failure, Order>> createOrder(Order order, int shopId) async {
    try {
      return await database.transaction(() async {
        // Insert order
        final orderCompanion = OrdersCompanion.insert(
          shopId: Value(shopId),
          customerName: order.customerName,
          customerPhone: order.customerPhone,
          customerAddress: Value(order.customerAddress),
          note: Value(order.note),
          totalAmount: order.totalAmount,
          discount: Value(order.discount),
          discountType: Value(order.discountType),
          discountValue: Value(order.discountValue),
          paymentStatus: Value(order.paymentStatus),
          paidAmount: Value(order.paidAmount),
          remainingAmount: Value(order.remainingAmount),
          isSynced: const Value(false),
          orderType: Value(order.orderType),
          parentOrderId: Value(order.parentOrderId),
          paymentMethod: Value(order.paymentMethod),
        );

        final orderId = await database.into(database.orders).insert(orderCompanion);

        // Insert order items
        for (final item in order.items) {
          final costPriceAtSale = await _calculateCostPriceAtSale(item.productId);
          final itemCompanion = OrderItemsCompanion.insert(
            orderId: orderId,
            productId: item.productId,
            quantity: Value(item.quantity),
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
            unit: Value(item.unit),
            costPriceAtSale: Value(costPriceAtSale),
          );
          await database.into(database.orderItems).insert(itemCompanion);
        }

        // Insert payment history if any
        for (final payment in order.paymentHistory) {
          await database.into(database.payments).insert(PaymentsCompanion.insert(
            orderId: orderId,
            amount: payment.amount,
            paymentMethod: payment.method,
            note: Value(payment.note),
            paymentDate: Value(payment.date),
          ));
        }

        // Return created order with ID
        final createdOrder = order.copyWith(id: orderId);
        return Either.right(createdOrder);
      });
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to create order: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Order>> createOrderWithInventoryDeduction(Order order, int shopId, dynamic deductInventoryUseCase) async {
    try {
      return await database.transaction(() async {
        // Step 1: Validate and deduct inventory BEFORE creating order
        for (final item in order.items) {
          // Get product info for error messages
          final productData = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(item.productId)))
            .getSingle();

          // Get current product stock
          final productInventory = await (database.select(database.inventory)
            ..where((tbl) => tbl.itemId.equals(item.productId) & tbl.itemType.equals('product') & tbl.shopId.equals(shopId)))
            .getSingleOrNull();
          final productStock = productInventory?.quantity ?? 0;

          // Get recipe (if any)
          final recipeData = await (database.select(database.recipes)
            ..where((tbl) => tbl.productId.equals(item.productId)))
            .getSingleOrNull();

          // Determine how much can be served from product stock vs recipe
          final qtyFromProduct = productStock >= item.quantity ? item.quantity : productStock;
          final qtyFromRecipe = item.quantity - qtyFromProduct;

          if (qtyFromRecipe > 0) {
            // Need to use recipe for remaining quantity
            if (recipeData == null) {
              // No recipe and not enough product stock → block sale
              throw InventoryFailure(
                'Không đủ tồn kho cho sản phẩm: ${productData.name}. '
                'Hiện có: $productStock, Cần: ${item.quantity}'
              );
            }

            // Get recipe items
            final recipeItemsData = await (database.select(database.recipeItems)
              ..where((tbl) => tbl.recipeId.equals(recipeData.id)))
              .get();

            // Check and deduct materials for the remaining qty
            for (final recipeItem in recipeItemsData) {
              final requiredQuantity = recipeItem.quantity * qtyFromRecipe;

              final inventoryData = await (database.select(database.inventory)
                ..where((tbl) => tbl.itemId.equals(recipeItem.materialId) & tbl.itemType.equals('material') & tbl.shopId.equals(shopId)))
                .getSingleOrNull();

              if (inventoryData == null) {
                throw Exception('Không tìm thấy tồn kho cho nguyên liệu ID: ${recipeItem.materialId}');
              }

              if (inventoryData.quantity < requiredQuantity) {
                final materialData = await (database.select(database.materials)
                  ..where((tbl) => tbl.id.equals(recipeItem.materialId)))
                  .getSingle();

                throw InventoryFailure(
                  'Không đủ nguyên liệu để bán ${productData.name}: ${materialData.name}. '
                  'Hiện có: ${inventoryData.quantity}, Cần: $requiredQuantity'
                );
              }

              await (database.update(database.inventory)
                ..where((tbl) => tbl.itemId.equals(recipeItem.materialId) & tbl.itemType.equals('material') & tbl.shopId.equals(shopId)))
                .write(InventoryCompanion(
                  quantity: Value(inventoryData.quantity - requiredQuantity),
                  updatedAt: Value(DateTime.now()),
                ));
            }
          }

          // Deduct from product stock if any
          if (qtyFromProduct > 0 && productInventory != null) {
            await (database.update(database.inventory)
              ..where((tbl) => tbl.itemId.equals(item.productId) & tbl.itemType.equals('product') & tbl.shopId.equals(shopId)))
              .write(InventoryCompanion(
                quantity: Value(productStock - qtyFromProduct),
                updatedAt: Value(DateTime.now()),
              ));
          }
        }
        
        // Step 2: Create order (after inventory deduction succeeds)
        final orderCompanion = OrdersCompanion.insert(
          shopId: Value(shopId),
          customerName: order.customerName,
          customerPhone: order.customerPhone,
          customerAddress: Value(order.customerAddress),
          note: Value(order.note),
          totalAmount: order.totalAmount,
          discount: Value(order.discount),
          discountType: Value(order.discountType),
          discountValue: Value(order.discountValue),
          paymentStatus: Value(order.paymentStatus),
          paidAmount: Value(order.paidAmount),
          remainingAmount: Value(order.remainingAmount),
          isSynced: const Value(false),
          orderType: Value(order.orderType),
          parentOrderId: Value(order.parentOrderId),
          paymentMethod: Value(order.paymentMethod),
        );

        final orderId = await database.into(database.orders).insert(orderCompanion);

        // Insert order items
        for (final item in order.items) {
          final costPriceAtSale = await _calculateCostPriceAtSale(item.productId);
          final itemCompanion = OrderItemsCompanion.insert(
            orderId: orderId,
            productId: item.productId,
            quantity: Value(item.quantity),
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
            unit: Value(item.unit),
            costPriceAtSale: Value(costPriceAtSale),
          );
          await database.into(database.orderItems).insert(itemCompanion);
        }

        // Return created order with ID
        final createdOrder = order.copyWith(id: orderId);
        return Either.right(createdOrder);
      });
    } on InventoryFailure catch (e) {
      return Either.left(e);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to create order with inventory deduction: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getOrders(int shopId) async {
    try {
      final query = database.select(database.orders);
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final ordersQuery = await query.get();
      
      final orders = <Order>[];
      for (final orderData in ordersQuery) {
        final itemsQuery = await (database.select(database.orderItems)
          ..where((tbl) => tbl.orderId.equals(orderData.id)))
          .get();
        
        final items = <OrderItem>[];
        for (final item in itemsQuery) {
          // Join with products table to get product name and sku
          final productQuery = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(item.productId)))
            .getSingleOrNull();
          
          items.add(OrderItem(
            id: item.id,
            orderId: item.orderId,
            productId: item.productId,
            productName: productQuery?.name ?? 'Unknown Product',
            productSku: productQuery?.sku ?? '',
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
            unit: item.unit,
            createdAt: item.createdAt,
            costPriceAtSale: item.costPriceAtSale,
          ));
        }

        // Get payment history
        final paymentsQuery = await (database.select(database.payments)
          ..where((tbl) => tbl.orderId.equals(orderData.id)))
          .get();
        
        final paymentHistory = paymentsQuery.map((p) => PaymentRecord(
          date: p.paymentDate,
          amount: p.amount,
          method: p.paymentMethod,
          note: p.note ?? '',
        )).toList();

        orders.add(Order(
          id: orderData.id,
          shopId: orderData.shopId ?? 0,
          customerName: orderData.customerName,
          customerPhone: orderData.customerPhone,
          customerAddress: orderData.customerAddress,
          note: orderData.note,
          totalAmount: orderData.totalAmount,
          discount: orderData.discount,
          discountType: orderData.discountType,
          discountValue: orderData.discountValue,
          paymentStatus: orderData.paymentStatus,
          paidAmount: orderData.paidAmount,
          remainingAmount: orderData.remainingAmount,
          createdAt: orderData.createdAt,
          updatedAt: orderData.updatedAt,
          isSynced: orderData.isSynced,
          items: items,
          orderType: orderData.orderType,
          parentOrderId: orderData.parentOrderId,
          paymentMethod: orderData.paymentMethod,
          paymentHistory: paymentHistory,
        ));
      }

      return Either.right(orders);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get orders: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Order>> updateOrder(Order order) async {
    try {
      return await database.transaction(() async {
        // Update order
        await (database.update(database.orders)
          ..where((tbl) => tbl.id.equals(order.id)))
          .write(OrdersCompanion(
            customerName: Value(order.customerName),
            customerPhone: Value(order.customerPhone),
            customerAddress: Value(order.customerAddress),
            note: Value(order.note),
            totalAmount: Value(order.totalAmount),
            discount: Value(order.discount),
            discountType: Value(order.discountType),
            discountValue: Value(order.discountValue),
            paymentStatus: Value(order.paymentStatus),
            paidAmount: Value(order.paidAmount),
            remainingAmount: Value(order.remainingAmount),
            updatedAt: Value(DateTime.now()),
            isSynced: Value(order.isSynced),
            orderType: Value(order.orderType),
            parentOrderId: Value(order.parentOrderId),
            paymentMethod: Value(order.paymentMethod),
          ));

        // For simplicity, we assume items are already there or we don't update them here.
        // But we MUST update payment history.
        // Delete old payments and insert new ones to be sure (or just insert new ones if we track by date)
        await (database.delete(database.payments)
          ..where((tbl) => tbl.orderId.equals(order.id)))
          .go();
        
        for (final payment in order.paymentHistory) {
          await database.into(database.payments).insert(PaymentsCompanion.insert(
            orderId: order.id,
            amount: payment.amount,
            paymentMethod: payment.method,
            note: Value(payment.note),
            paymentDate: Value(payment.date),
          ));
        }

        return Either.right(order);
      });
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to update order: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Order>> getOrderById(int id) async {
    try {
      final orderData = await (database.select(database.orders)
        ..where((tbl) => tbl.id.equals(id)))
        .getSingle();

      final itemsQuery = await (database.select(database.orderItems)
        ..where((tbl) => tbl.orderId.equals(id)))
        .get();

      final items = <OrderItem>[];
      for (final item in itemsQuery) {
        // Join with products table to get product name and sku
        final productQuery = await (database.select(database.products)
          ..where((tbl) => tbl.id.equals(item.productId)))
          .getSingleOrNull();
        
        items.add(OrderItem(
          id: item.id,
          orderId: item.orderId,
          productId: item.productId,
          productName: productQuery?.name ?? 'Unknown Product',
          productSku: productQuery?.sku ?? '',
          quantity: item.quantity,
          unitPrice: item.unitPrice,
          subtotal: item.subtotal,
          createdAt: item.createdAt,
          costPriceAtSale: item.costPriceAtSale,
        ));
      }

      // Get payment history
      final paymentsQuery = await (database.select(database.payments)
        ..where((tbl) => tbl.orderId.equals(id)))
        .get();
      
      final paymentHistory = paymentsQuery.map((p) => PaymentRecord(
        date: p.paymentDate,
        amount: p.amount,
        method: p.paymentMethod,
        note: p.note ?? '',
      )).toList();

      final order = Order(
        id: orderData.id,
        shopId: orderData.shopId ?? 0,
        customerName: orderData.customerName,
        customerPhone: orderData.customerPhone,
        customerAddress: orderData.customerAddress,
        note: orderData.note,
        totalAmount: orderData.totalAmount,
        discount: orderData.discount,
        discountType: orderData.discountType,
        discountValue: orderData.discountValue,
        paymentStatus: orderData.paymentStatus,
        paidAmount: orderData.paidAmount,
        remainingAmount: orderData.remainingAmount,
        createdAt: orderData.createdAt,
        updatedAt: orderData.updatedAt,
        isSynced: orderData.isSynced,
        items: items,
        orderType: orderData.orderType,
        parentOrderId: orderData.parentOrderId,
        paymentMethod: orderData.paymentMethod,
        paymentHistory: paymentHistory,
      );

      return Either.right(order);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get order: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> updatePaymentStatus(int orderId, String status, int paidAmount) async {
    try {
      await (database.update(database.orders)
        ..where((tbl) => tbl.id.equals(orderId)))
        .write(OrdersCompanion(
          paymentStatus: Value(status),
          paidAmount: Value(paidAmount),
          updatedAt: Value(DateTime.now()),
        ));

      return Either.right(unit);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to update payment status: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getOrdersByCustomerPhone(int shopId, String phone) async {
    try {
      final query = database.select(database.orders)..where((tbl) => tbl.customerPhone.equals(phone));
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      final ordersQuery = await query.get();

      final orders = <Order>[];
      for (final orderData in ordersQuery) {
        final itemsQuery = await (database.select(database.orderItems)
          ..where((tbl) => tbl.orderId.equals(orderData.id)))
          .get();

        final items = <OrderItem>[];
        for (final item in itemsQuery) {
          // Join with products table to get product name and sku
          final productQuery = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(item.productId)))
            .getSingleOrNull();
          
          items.add(OrderItem(
            id: item.id,
            orderId: item.orderId,
            productId: item.productId,
            productName: productQuery?.name ?? 'Unknown Product',
            productSku: productQuery?.sku ?? '',
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
            unit: item.unit,
            createdAt: item.createdAt,
            costPriceAtSale: item.costPriceAtSale,
          ));
        }

        // Get payment history
        final paymentsQuery = await (database.select(database.payments)
          ..where((tbl) => tbl.orderId.equals(orderData.id)))
          .get();
        
        final paymentHistory = paymentsQuery.map((p) => PaymentRecord(
          date: p.paymentDate,
          amount: p.amount,
          method: p.paymentMethod,
          note: p.note ?? '',
        )).toList();

        orders.add(Order(
          id: orderData.id,
          shopId: orderData.shopId ?? 0,
          customerName: orderData.customerName,
          customerPhone: orderData.customerPhone,
          customerAddress: orderData.customerAddress,
          note: orderData.note,
          totalAmount: orderData.totalAmount,
          discount: orderData.discount,
          discountType: orderData.discountType,
          discountValue: orderData.discountValue,
          paymentStatus: orderData.paymentStatus,
          paidAmount: orderData.paidAmount,
          remainingAmount: orderData.remainingAmount,
          createdAt: orderData.createdAt,
          updatedAt: orderData.updatedAt,
          isSynced: orderData.isSynced,
          items: items,
          orderType: orderData.orderType,
          parentOrderId: orderData.parentOrderId,
          paymentMethod: orderData.paymentMethod,
          paymentHistory: paymentHistory,
        ));
      }

      return Either.right(orders);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get orders by phone: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Unit>> deleteOrder(int orderId) async {
    try {
      return await database.transaction(() async {
        // Delete order items first (cascade should handle this, but being explicit)
        await (database.delete(database.orderItems)
          ..where((tbl) => tbl.orderId.equals(orderId)))
          .go();
        
        // Delete order
        await (database.delete(database.orders)
          ..where((tbl) => tbl.id.equals(orderId)))
          .go();
        
        return Either.right(unit);
      });
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to delete order: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Order>>> getOrdersForReport(int shopId, {DateTime? from, DateTime? to}) async {
    try {
      final query = database.select(database.orders)
        ..where((tbl) => tbl.orderType.equals('sale'));
      if (shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(shopId));
      }
      if (from != null) {
        query.where((tbl) => tbl.createdAt.isBiggerOrEqualValue(from));
      }
      if (to != null) {
        // to cuối ngày (23:59:59)
        final toEndOfDay = DateTime(to.year, to.month, to.day, 23, 59, 59);
        query.where((tbl) => tbl.createdAt.isSmallerOrEqualValue(toEndOfDay));
      }

      final ordersQuery = await query.get();

      final orders = <Order>[];
      for (final orderData in ordersQuery) {
        final itemsQuery = await (database.select(database.orderItems)
          ..where((tbl) => tbl.orderId.equals(orderData.id)))
          .get();

        final items = <OrderItem>[];
        for (final item in itemsQuery) {
          final productQuery = await (database.select(database.products)
            ..where((tbl) => tbl.id.equals(item.productId)))
            .getSingleOrNull();

          items.add(OrderItem(
            id: item.id,
            orderId: item.orderId,
            productId: item.productId,
            productName: productQuery?.name ?? 'Sản phẩm đã xóa',
            productSku: productQuery?.sku ?? '',
            quantity: item.quantity,
            unitPrice: item.unitPrice,
            subtotal: item.subtotal,
            unit: item.unit,
            createdAt: item.createdAt,
            costPriceAtSale: item.costPriceAtSale,
          ));
        }

        orders.add(Order(
          id: orderData.id,
          shopId: orderData.shopId ?? 0,
          customerName: orderData.customerName,
          customerPhone: orderData.customerPhone,
          customerAddress: orderData.customerAddress,
          note: orderData.note,
          totalAmount: orderData.totalAmount,
          discount: orderData.discount,
          discountType: orderData.discountType,
          discountValue: orderData.discountValue,
          paymentStatus: orderData.paymentStatus,
          paidAmount: orderData.paidAmount,
          remainingAmount: orderData.remainingAmount,
          createdAt: orderData.createdAt,
          updatedAt: orderData.updatedAt,
          isSynced: orderData.isSynced,
          items: items,
          orderType: orderData.orderType,
          parentOrderId: orderData.parentOrderId,
          paymentMethod: orderData.paymentMethod,
          paymentHistory: const [],
        ));
      }

      return Either.right(orders);
    } catch (e) {
      return Either.left(DatabaseFailure('Failed to get orders for report: ${e.toString()}'));
    }
  }

  Future<int> _calculateCostPriceAtSale(int productId) async {
    final product = await (database.select(database.products)
          ..where((tbl) => tbl.id.equals(productId)))
        .getSingleOrNull();
    if (product == null) return 0;

    if (product.isRecipeRequired) {
      final recipe = await (database.select(database.recipes)
            ..where((tbl) => tbl.productId.equals(productId)))
          .getSingleOrNull();
      if (recipe != null) {
        final recipeItems = await (database.select(database.recipeItems)
              ..where((tbl) => tbl.recipeId.equals(recipe.id)))
            .get();
        
        int totalRecipeCost = 0;
        for (final recipeItem in recipeItems) {
          final material = await (database.select(database.materials)
                ..where((tbl) => tbl.id.equals(recipeItem.materialId)))
              .getSingleOrNull();
          if (material != null) {
            totalRecipeCost += recipeItem.quantity * (material.costPrice);
          }
        }
        return totalRecipeCost;
      }
    }
    
    return product.costPrice;
  }

  @override
  Future<Either<Failure, Unit>> updateCustomerInfoByPhone(
    int shopId,
    String oldPhone,
    String newName,
    String newPhone,
  ) async {
    try {
      await database.transaction(() async {
        await (database.update(database.orders)
              ..where((tbl) =>
                  tbl.customerPhone.equals(oldPhone.trim()) &
                  tbl.shopId.equals(shopId)))
            .write(OrdersCompanion(
          customerName: Value(newName),
          customerPhone: Value(newPhone.trim()),
          updatedAt: Value(DateTime.now()),
        ));
      });
      return Either.right(unit);
    } catch (e) {
      return Either.left(
          DatabaseFailure('Failed to update customer info: ${e.toString()}'));
    }
  }
}
