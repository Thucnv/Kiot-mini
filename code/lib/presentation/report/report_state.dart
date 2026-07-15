enum ReportDateFilter { today, week, month, custom }

/// Dữ liệu một ngày dùng cho biểu đồ
class DailyRevenue {
  final DateTime date;
  final int revenue;

  const DailyRevenue({required this.date, required this.revenue});
}

/// Top sản phẩm bán chạy
class TopProduct {
  final int productId;
  final String productName;
  final int totalQuantity;
  final int totalRevenue;
  final int totalProfit;

  const TopProduct({
    required this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
  });
}

/// Top khách nợ
class TopDebtCustomer {
  final String name;
  final String phone;
  final int totalDebt;
  final int invoiceCount;

  const TopDebtCustomer({
    required this.name,
    required this.phone,
    required this.totalDebt,
    required this.invoiceCount,
  });
}

/// Tồn kho theo sản phẩm/nguyên liệu
class StockItem {
  final int id;
  final String name;
  final String sku;
  final int stock;
  final int costPrice;
  final int stockValue; // stock * costPrice
  final int minStockAlert;
  final String itemType; // 'product' or 'material'

  const StockItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.stock,
    required this.costPrice,
    required this.stockValue,
    required this.minStockAlert,
    required this.itemType,
  });

  bool get isLowStock => minStockAlert > 0 && stock <= minStockAlert;
}

class ReportState {
  final bool isLoading;
  final String? errorMessage;
  final ReportDateFilter selectedFilter;
  final DateTime? customFrom;
  final DateTime? customTo;

  // --- Tab 1: Doanh thu ---
  final int totalRevenue;
  final int orderCount;
  final List<DailyRevenue> dailyRevenues;
  final List<TopProduct> topProducts;

  // --- Tab 2: Lợi nhuận ---
  final int totalProfit;
  final bool hasMissingCostData; // true nếu có items costPriceAtSale == null

  // --- Tab 3: Công nợ ---
  final int totalDebt;
  final int debtCustomerCount;
  final List<TopDebtCustomer> topDebtCustomers;

  // --- Tab 4: Tồn kho ---
  final int totalStockValue;
  final List<StockItem> lowStockItems;
  final List<StockItem> allStockItems;

  const ReportState({
    this.isLoading = false,
    this.errorMessage,
    this.selectedFilter = ReportDateFilter.month,
    this.customFrom,
    this.customTo,
    this.totalRevenue = 0,
    this.orderCount = 0,
    this.dailyRevenues = const [],
    this.topProducts = const [],
    this.totalProfit = 0,
    this.hasMissingCostData = false,
    this.totalDebt = 0,
    this.debtCustomerCount = 0,
    this.topDebtCustomers = const [],
    this.totalStockValue = 0,
    this.lowStockItems = const [],
    this.allStockItems = const [],
  });

  double get profitMargin =>
      totalRevenue > 0 ? (totalProfit / totalRevenue) * 100 : 0;

  int get avgOrderValue => orderCount > 0 ? totalRevenue ~/ orderCount : 0;

  ReportState copyWith({
    bool? isLoading,
    String? errorMessage,
    ReportDateFilter? selectedFilter,
    DateTime? customFrom,
    DateTime? customTo,
    int? totalRevenue,
    int? orderCount,
    List<DailyRevenue>? dailyRevenues,
    List<TopProduct>? topProducts,
    int? totalProfit,
    bool? hasMissingCostData,
    int? totalDebt,
    int? debtCustomerCount,
    List<TopDebtCustomer>? topDebtCustomers,
    int? totalStockValue,
    List<StockItem>? lowStockItems,
    List<StockItem>? allStockItems,
    bool clearError = false,
  }) {
    return ReportState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedFilter: selectedFilter ?? this.selectedFilter,
      customFrom: customFrom ?? this.customFrom,
      customTo: customTo ?? this.customTo,
      totalRevenue: totalRevenue ?? this.totalRevenue,
      orderCount: orderCount ?? this.orderCount,
      dailyRevenues: dailyRevenues ?? this.dailyRevenues,
      topProducts: topProducts ?? this.topProducts,
      totalProfit: totalProfit ?? this.totalProfit,
      hasMissingCostData: hasMissingCostData ?? this.hasMissingCostData,
      totalDebt: totalDebt ?? this.totalDebt,
      debtCustomerCount: debtCustomerCount ?? this.debtCustomerCount,
      topDebtCustomers: topDebtCustomers ?? this.topDebtCustomers,
      totalStockValue: totalStockValue ?? this.totalStockValue,
      lowStockItems: lowStockItems ?? this.lowStockItems,
      allStockItems: allStockItems ?? this.allStockItems,
    );
  }
}
