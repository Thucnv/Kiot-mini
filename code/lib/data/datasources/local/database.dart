import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

class OrderItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get productId => integer()();
  IntColumn get quantity => integer().withDefault(const Constant(1))();
  IntColumn get unitPrice => integer()();
  IntColumn get subtotal => integer()();
  TextColumn get unit => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get costPriceAtSale => integer().nullable()();
}

class Orders extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get customerName => text()();
  TextColumn get customerPhone => text()();
  TextColumn get customerAddress => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get totalAmount => integer()();
  IntColumn get discount => integer().withDefault(const Constant(0))();
  TextColumn get discountType => text().withDefault(const Constant('amount'))(); // amount or percent
  IntColumn get discountValue => integer().withDefault(const Constant(0))();
  TextColumn get paymentStatus => text().withDefault(const Constant('paid'))(); // paid, partial, debt, fully_collected
  IntColumn get paidAmount => integer().withDefault(const Constant(0))();
  IntColumn get remainingAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  TextColumn get orderType => text().withDefault(const Constant('sale'))(); // sale, debt_collection
  IntColumn get parentOrderId => integer().nullable()();
  TextColumn get paymentMethod => text().withDefault(const Constant('Tiền mặt'))();
}

class Inventory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  IntColumn get itemId => integer()();
  TextColumn get itemType => text()(); // material or product
  IntColumn get quantity => integer().withDefault(const Constant(0))();
  IntColumn get minStockAlert => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Materials extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get name => text()();
  TextColumn get sku => text()();
  TextColumn get unit => text()(); // g, ml, cái, etc.
  IntColumn get minStockAlert => integer().withDefault(const Constant(0))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  IntColumn get costPrice => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class ProductGroups extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get name => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class ProductImages extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get imagePath => text()();
  IntColumn get displayOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get name => text()();
  TextColumn get sku => text().unique()();
  IntColumn get categoryId => integer().nullable()();
  IntColumn get groupId => integer().nullable().references(ProductGroups, #id)();
  IntColumn get price => integer()();
  IntColumn get costPrice => integer().withDefault(const Constant(0))();
  TextColumn get unit => text().nullable()();
  TextColumn get description => text().nullable()();
  BoolColumn get isRecipeRequired => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get stock => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Recipes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId => integer().unique().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class RecipeItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get recipeId => integer().references(Recipes, #id, onDelete: KeyAction.cascade)();
  IntColumn get materialId => integer().references(Materials, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantity => integer()(); // quantity per unit of product
  TextColumn get unit => text()();
}

class Payments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get orderId => integer().references(Orders, #id, onDelete: KeyAction.cascade)();
  IntColumn get amount => integer()();
  TextColumn get paymentMethod => text()(); // cash, transfer, card
  TextColumn get note => text().nullable()();
  DateTimeColumn get paymentDate => dateTime().withDefault(currentDateAndTime)();
}

class StockIn extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  IntColumn get itemId => integer()();
  TextColumn get itemType => text()(); // material or product
  IntColumn get quantity => integer()();
  IntColumn get costPrice => integer()();
  TextColumn get supplier => text().nullable()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();
}

class ImportReceipts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get receiptCode => text()(); // PN00001, PN00002, etc.
  TextColumn get supplier => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get totalAmount => integer().withDefault(const Constant(0))();
  TextColumn get status => text().withDefault(const Constant('completed'))(); // completed, partial_cancelled, cancelled
  DateTimeColumn get receiptDate => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class ImportReceiptItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get receiptId => integer().references(ImportReceipts, #id, onDelete: KeyAction.cascade)();
  IntColumn get itemId => integer()();
  TextColumn get itemType => text()(); // material or product
  IntColumn get quantity => integer()();
  IntColumn get originalQuantity => integer()(); // For tracking partial cancellations
  IntColumn get costPrice => integer()();
  IntColumn get subtotal => integer()();
  TextColumn get unit => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

@DataClassName('ShopData')
class Shops extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get ownerName => text()();
  TextColumn get phone => text()();
  TextColumn get email => text().nullable()();
  TextColumn get firebaseUid => text().nullable()();
  TextColumn get address => text().nullable()();
  TextColumn get logoPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class PrinterConfigs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get type => text().withDefault(const Constant('thermal'))(); // thermal | office
  TextColumn get language => text().withDefault(const Constant('escpos'))(); // escpos | tspl
  TextColumn get tsplMedia => text().withDefault(const Constant('continuous'))(); // continuous | gap
  RealColumn get tsplGapMm => real().withDefault(const Constant(3.0))();
  RealColumn get tsplLabelHeightMm => real().withDefault(const Constant(40.0))();
  TextColumn get mode => text().withDefault(const Constant('bluetooth'))(); // bluetooth | wifi
  TextColumn get paperSize => text().withDefault(const Constant('80'))(); // 58 | 80
  TextColumn get btDeviceName => text().nullable()();
  TextColumn get btMacAddress => text().nullable()();
  TextColumn get wifiName => text().nullable()();
  TextColumn get wifiIp => text().nullable()();
  IntColumn get wifiPort => integer().withDefault(const Constant(9100))();
  BoolColumn get useVietnamese => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Suppliers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get name => text()();
  TextColumn get phone => text()();
  TextColumn get address => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// Bảng lưu thông tin riêng của khách hàng (độc lập với đơn hàng)
class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get shopId => integer().nullable().references(Shops, #id)();
  TextColumn get name => text()();
  TextColumn get phone => text()(); // unique per shopId, enforced in app logic
  TextColumn get note => text().nullable()(); // ghi chú riêng: địa chỉ, cách liên hệ, v.v.
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

@DriftDatabase(tables: [
  Orders,
  OrderItems,
  Inventory,
  Materials,
  Products,
  ProductGroups,
  ProductImages,
  Recipes,
  RecipeItems,
  Payments,
  StockIn,
  Shops,
  ImportReceipts,
  ImportReceiptItems,
  Suppliers,
  PrinterConfigs,
  Customers,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase(QueryExecutor e) : super(e);

  @override
  int get schemaVersion => 13;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (migrator, from, to) async {
          if (from < 3) {
            await migrator.createTable(printerConfigs);
          }
          if (from < 4) {
            await migrator.addColumn(printerConfigs, printerConfigs.type);
          }
          if (from < 6) {
            await migrator.addColumn(printerConfigs, printerConfigs.language);
          }
          if (from < 7) {
            await migrator.addColumn(printerConfigs, printerConfigs.tsplMedia);
            await migrator.addColumn(printerConfigs, printerConfigs.tsplGapMm);
            await migrator.addColumn(
                printerConfigs, printerConfigs.tsplLabelHeightMm);
          }
          if (from < 8) {
            await migrator.addColumn(orderItems, orderItems.unit);
          }
          if (from < 9) {
            await migrator.addColumn(printerConfigs, printerConfigs.useVietnamese);
          }
          // For version 10 & 11, check schema dynamically to heal database
          final materialsColumns = await customSelect("PRAGMA table_info(materials)").get();
          final hasCostPrice = materialsColumns.any((row) => row.read<String>('name') == 'cost_price');
          if (!hasCostPrice) {
            await migrator.addColumn(materials, materials.costPrice);
          }

          final orderItemsColumns = await customSelect("PRAGMA table_info(order_items)").get();
          final hasCostPriceAtSale = orderItemsColumns.any((row) => row.read<String>('name') == 'cost_price_at_sale');
          if (!hasCostPriceAtSale) {
            await migrator.addColumn(orderItems, orderItems.costPriceAtSale);
          }

          // Backfill NULL values to 0
          await customStatement('UPDATE materials SET cost_price = 0 WHERE cost_price IS NULL');

          if (from < 13) {
            await migrator.createTable(customers);
          }
        },
      );

  static AppDatabase open() {
    return AppDatabase(LazyDatabase(() async {
      final dbDir = await getApplicationDocumentsDirectory();
      final file = File(p.join(dbDir.path, 'kiotpro_pos.db'));
      return NativeDatabase.createInBackground(file);
    }));
  }
}
