import 'package:drift/drift.dart' show Constant;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart'
    hide Material, Product, Order, OrderItem;
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/usecases/get_orders_for_report_usecase.dart';
import 'package:kiotpro_pos/presentation/report/report_state.dart';

class ReportNotifier extends StateNotifier<ReportState> {
  final GetOrdersForReportUseCase _useCase;
  final AppDatabase _database;
  final int _shopId;

  ReportNotifier({
    required GetOrdersForReportUseCase useCase,
    required AppDatabase database,
    required int shopId,
  })  : _useCase = useCase,
        _database = database,
        _shopId = shopId,
        super(const ReportState()) {
    loadReport();
  }

  /// Trả về [from, to] dựa vào filter đang chọn
  (DateTime, DateTime) _getDateRange() {
    final now = DateTime.now();
    switch (state.selectedFilter) {
      case ReportDateFilter.today:
        final start = DateTime(now.year, now.month, now.day);
        return (start, now);
      case ReportDateFilter.week:
        final start = now.subtract(Duration(days: now.weekday - 1));
        return (DateTime(start.year, start.month, start.day), now);
      case ReportDateFilter.month:
        return (DateTime(now.year, now.month, 1), now);
      case ReportDateFilter.custom:
        return (
          state.customFrom ?? DateTime(now.year, now.month, 1),
          state.customTo ?? now,
        );
    }
  }

  Future<void> loadReport() async {
    state = state.copyWith(isLoading: true, clearError: true);

    final (from, to) = _getDateRange();

    // === Load orders cho doanh thu & lợi nhuận ===
    final result = await _useCase(_shopId, from: from, to: to);

    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (orders) async {
        // --- Tính doanh thu ---
        final totalRevenue =
            orders.fold<int>(0, (sum, o) => sum + o.totalAmount);
        final orderCount = orders.length;

        // --- Biểu đồ theo ngày ---
        final dailyRevenues = _buildDailyRevenues(orders, from, to);

        // --- Top sản phẩm ---
        final topProducts = _buildTopProducts(orders);

        // --- Lợi nhuận ---
        int totalProfit = 0;
        bool hasMissingCostData = false;
        for (final order in orders) {
          for (final item in order.items) {
            if (item.costPriceAtSale != null) {
              totalProfit +=
                  item.subtotal - (item.quantity * item.costPriceAtSale!);
            } else {
              hasMissingCostData = true;
            }
          }
        }

        state = state.copyWith(
          totalRevenue: totalRevenue,
          orderCount: orderCount,
          dailyRevenues: dailyRevenues,
          topProducts: topProducts,
          totalProfit: totalProfit,
          hasMissingCostData: hasMissingCostData,
        );

        // === Load công nợ & tồn kho (live, không filter ngày) ===
        await _loadDebtData();
        await _loadStockData();

        state = state.copyWith(isLoading: false);
      },
    );
  }

  Future<void> setFilter(ReportDateFilter filter) async {
    state = state.copyWith(selectedFilter: filter);
    await loadReport();
  }

  Future<void> setCustomDateRange(DateTime from, DateTime to) async {
    state = state.copyWith(
      selectedFilter: ReportDateFilter.custom,
      customFrom: from,
      customTo: to,
    );
    await loadReport();
  }

  // ============ Private helpers ============

  List<DailyRevenue> _buildDailyRevenues(
      List<Order> orders, DateTime from, DateTime to) {
    final days = to.difference(from).inDays + 1;
    // Nếu khoảng > 60 ngày → nhóm theo tuần để tránh quá nhiều cột
    if (days > 60) {
      return _buildWeeklyRevenues(orders, from, to);
    }

    final Map<String, int> dayMap = {};
    for (final order in orders) {
      final key =
          '${order.createdAt.year}-${order.createdAt.month.toString().padLeft(2, '0')}-${order.createdAt.day.toString().padLeft(2, '0')}';
      dayMap[key] = (dayMap[key] ?? 0) + order.totalAmount;
    }

    final List<DailyRevenue> result = [];
    for (int i = 0; i < days; i++) {
      final date = from.add(Duration(days: i));
      final key =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
      result.add(DailyRevenue(date: date, revenue: dayMap[key] ?? 0));
    }
    return result;
  }

  List<DailyRevenue> _buildWeeklyRevenues(
      List<Order> orders, DateTime from, DateTime to) {
    final Map<int, int> weekMap = {};
    for (final order in orders) {
      final weekIdx = order.createdAt.difference(from).inDays ~/ 7;
      if (weekIdx >= 0) {
        weekMap[weekIdx] = (weekMap[weekIdx] ?? 0) + order.totalAmount;
      }
    }
    final totalWeeks = to.difference(from).inDays ~/ 7 + 1;
    final List<DailyRevenue> result = [];
    for (int i = 0; i < totalWeeks; i++) {
      final date = from.add(Duration(days: i * 7));
      result.add(DailyRevenue(date: date, revenue: weekMap[i] ?? 0));
    }
    return result;
  }

  List<TopProduct> _buildTopProducts(List<Order> orders) {
    final Map<int, Map<String, dynamic>> map = {};
    for (final order in orders) {
      for (final item in order.items) {
        if (!map.containsKey(item.productId)) {
          map[item.productId] = {
            'name': item.productName,
            'qty': 0,
            'revenue': 0,
            'profit': 0,
          };
        }
        map[item.productId]!['qty'] =
            (map[item.productId]!['qty'] as int) + item.quantity;
        map[item.productId]!['revenue'] =
            (map[item.productId]!['revenue'] as int) + item.subtotal;
        if (item.costPriceAtSale != null) {
          final profit = item.subtotal - (item.quantity * item.costPriceAtSale!);
          map[item.productId]!['profit'] =
              (map[item.productId]!['profit'] as int) + profit;
        }
      }
    }

    final list = map.entries
        .map((e) => TopProduct(
              productId: e.key,
              productName: e.value['name'] as String,
              totalQuantity: e.value['qty'] as int,
              totalRevenue: e.value['revenue'] as int,
              totalProfit: e.value['profit'] as int,
            ))
        .toList()
      ..sort((a, b) => b.totalQuantity.compareTo(a.totalQuantity));

    return list.take(10).toList();
  }

  Future<void> _loadDebtData() async {
    try {
      final query = _database.select(_database.orders)
        ..where((tbl) => tbl.orderType.equals('sale'));
      if (_shopId > 0) {
        query.where((tbl) => tbl.shopId.equals(_shopId));
      }
      final allOrders = await query.get();
      // Filter remainingAmount > 0 phía Dart (tránh Drift method ambiguity)
      final debtOrders =
          allOrders.where((o) => o.remainingAmount > 0).toList();

      final totalDebt =
          debtOrders.fold<int>(0, (sum, o) => sum + o.remainingAmount);

      // Group by phone
      final Map<String, Map<String, dynamic>> grouped = {};
      for (final o in debtOrders) {
        final key = o.customerPhone;
        if (!grouped.containsKey(key)) {
          grouped[key] = {
            'name': o.customerName,
            'phone': key,
            'debt': 0,
            'count': 0,
          };
        }
        grouped[key]!['debt'] =
            (grouped[key]!['debt'] as int) + o.remainingAmount;
        grouped[key]!['count'] = (grouped[key]!['count'] as int) + 1;
      }

      final topDebt = grouped.values
          .map((m) => TopDebtCustomer(
                name: m['name'] as String,
                phone: m['phone'] as String,
                totalDebt: m['debt'] as int,
                invoiceCount: m['count'] as int,
              ))
          .toList()
        ..sort((a, b) => b.totalDebt.compareTo(a.totalDebt));

      state = state.copyWith(
        totalDebt: totalDebt,
        debtCustomerCount: grouped.length,
        topDebtCustomers: topDebt.take(10).toList(),
      );
    } catch (_) {
      // Lỗi không critical, giữ giá trị cũ
    }
  }

  Future<void> _loadStockData() async {
    try {
      final List<StockItem> allItems = [];

      // Products từ bảng Products
      final productsQuery = _database.select(_database.products);
      if (_shopId > 0) {
        productsQuery.where((tbl) => tbl.shopId.equals(_shopId));
      }
      final products = await productsQuery.get();

      // Inventory cho products (để lấy stock thực tế & minStockAlert)
      final invQuery = _database.select(_database.inventory)
        ..where((tbl) => tbl.itemType.equals('product'));
      if (_shopId > 0) {
        invQuery.where((tbl) => tbl.shopId.equals(_shopId));
      }
      final invData = await invQuery.get();
      final invMap = {for (var i in invData) i.itemId: i};

      for (final p in products) {
        final inv = invMap[p.id];
        final stock = inv?.quantity ?? p.stock;
        final minAlert = inv?.minStockAlert ?? 0;
        allItems.add(StockItem(
          id: p.id,
          name: p.name,
          sku: p.sku,
          stock: stock,
          costPrice: p.costPrice,
          stockValue: stock * p.costPrice,
          minStockAlert: minAlert,
          itemType: 'product',
        ));
      }

      // Materials
      final matsQuery = _database.select(_database.materials);
      if (_shopId > 0) {
        matsQuery.where((tbl) => tbl.shopId.equals(_shopId));
      }
      final mats = await matsQuery.get();

      final matInvQuery = _database.select(_database.inventory)
        ..where((tbl) => tbl.itemType.equals('material'));
      if (_shopId > 0) {
        matInvQuery.where((tbl) => tbl.shopId.equals(_shopId));
      }
      final matInvData = await matInvQuery.get();
      final matInvMap = {for (var i in matInvData) i.itemId: i};

      for (final m in mats) {
        final inv = matInvMap[m.id];
        final stock = inv?.quantity ?? m.stock;
        final minAlert = inv?.minStockAlert ?? m.minStockAlert;
        allItems.add(StockItem(
          id: m.id,
          name: m.name,
          sku: m.sku,
          stock: stock,
          costPrice: m.costPrice,
          stockValue: stock * m.costPrice,
          minStockAlert: minAlert,
          itemType: 'material',
        ));
      }

      final totalStockValue =
          allItems.fold<int>(0, (sum, i) => sum + i.stockValue);
      final lowStock = allItems.where((i) => i.isLowStock).toList()
        ..sort((a, b) => a.stock.compareTo(b.stock));

      state = state.copyWith(
        totalStockValue: totalStockValue,
        allStockItems: allItems,
        lowStockItems: lowStock,
      );
    } catch (_) {
      // Lỗi không critical
    }
  }
}
