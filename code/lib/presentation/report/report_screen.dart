import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/presentation/report/report_notifier.dart';
import 'package:kiotpro_pos/presentation/report/report_provider.dart';
import 'package:kiotpro_pos/presentation/report/report_state.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  static const _tabs = [
    _TabInfo('Doanh thu', Icons.trending_up_rounded),
    _TabInfo('Lợi nhuận', Icons.account_balance_wallet_outlined),
    _TabInfo('Công nợ', Icons.assignment_late_outlined),
    _TabInfo('Tồn kho', Icons.inventory_2_outlined),
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
            locale: 'vi_VN', symbol: 'đ', decimalDigits: 0)
        .format(amount)
        .trim();
  }

  @override
  Widget build(BuildContext context) {
    final reportState = ref.watch(reportNotifierProvider);
    final notifier = ref.read(reportNotifierProvider.notifier);
    final currentTab = _tabController.index;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          _buildAppBar(reportState, notifier, currentTab),
        ],
        body: TabBarView(
          controller: _tabController,
          children: [
            _RevenueTab(state: reportState, formatCurrency: _formatCurrency),
            _ProfitTab(state: reportState, formatCurrency: _formatCurrency),
            _DebtTab(state: reportState, formatCurrency: _formatCurrency),
            _StockTab(state: reportState, formatCurrency: _formatCurrency),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(
      ReportState state, ReportNotifier notifier, int currentTab) {
    final showDateFilter = currentTab < 2; // Tab Doanh thu & Lợi nhuận
    return SliverAppBar(
      expandedHeight: showDateFilter ? 160 : 110,
      pinned: true,
      backgroundColor: const Color(0xFF0058A7),
      foregroundColor: Colors.white,
      title: Text(
        'Báo cáo',
        style: GoogleFonts.inter(
            fontWeight: FontWeight.w700, fontSize: 18, color: Colors.white),
      ),
      actions: [
        if (state.isLoading)
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Center(
                child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))),
          )
        else
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => notifier.loadReport(),
            tooltip: 'Làm mới',
          ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0058A7), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (showDateFilter)
                _buildFilterBar(state, notifier),
              _buildTabBar(),
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterBar(ReportState state, ReportNotifier notifier) {
    final filters = [
      (ReportDateFilter.today, 'Hôm nay'),
      (ReportDateFilter.week, 'Tuần này'),
      (ReportDateFilter.month, 'Tháng này'),
      (ReportDateFilter.custom, 'Tùy chọn'),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((f) {
            final isSelected = state.selectedFilter == f.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () async {
                  if (f.$1 == ReportDateFilter.custom) {
                    await _pickCustomRange(state, notifier);
                  } else {
                    await notifier.setFilter(f.$1);
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.4)),
                  ),
                  child: Text(
                    f.$2,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? const Color(0xFF0058A7)
                          : Colors.white,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicatorColor: Colors.white,
      indicatorWeight: 3,
      labelColor: Colors.white,
      unselectedLabelColor: Colors.white60,
      labelStyle:
          GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700),
      unselectedLabelStyle:
          GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500),
      tabs: _tabs
          .map((t) => Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(t.icon, size: 16),
                    const SizedBox(width: 6),
                    Text(t.label),
                  ],
                ),
              ))
          .toList(),
    );
  }

  Future<void> _pickCustomRange(
      ReportState state, ReportNotifier notifier) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 2),
      lastDate: now,
      initialDateRange: DateTimeRange(
        start: state.customFrom ?? DateTime(now.year, now.month, 1),
        end: state.customTo ?? now,
      ),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF0058A7),
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      await notifier.setCustomDateRange(picked.start, picked.end);
    }
  }
}

class _TabInfo {
  final String label;
  final IconData icon;
  const _TabInfo(this.label, this.icon);
}

// ======================================================================
// TAB 1: DOANH THU
// ======================================================================
class _RevenueTab extends StatelessWidget {
  final ReportState state;
  final String Function(int) formatCurrency;

  const _RevenueTab({required this.state, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        // handled by parent via IconButton
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Summary cards
          Row(
            children: [
              Expanded(
                child: _SummaryCard(
                  label: 'Doanh thu',
                  value: formatCurrency(state.totalRevenue),
                  icon: Icons.payments_outlined,
                  color: const Color(0xFF0058A7),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryCard(
                  label: 'Số đơn',
                  value: '${state.orderCount}',
                  icon: Icons.receipt_long_outlined,
                  color: const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _SummaryCard(
            label: 'Doanh thu trung bình / đơn',
            value: formatCurrency(state.avgOrderValue),
            icon: Icons.bar_chart_rounded,
            color: const Color(0xFF8B5CF6),
            fullWidth: true,
          ),
          const SizedBox(height: 20),

          // Chart
          _SectionHeader('Biểu đồ doanh thu'),
          const SizedBox(height: 8),
          _RevenueChart(dailyRevenues: state.dailyRevenues),
          const SizedBox(height: 20),

          // Top products
          _SectionHeader('Top sản phẩm bán chạy'),
          const SizedBox(height: 8),
          if (state.topProducts.isEmpty)
            _EmptyState('Không có dữ liệu bán hàng\ntrong kỳ này')
          else
            ...state.topProducts.asMap().entries.map((e) =>
                _TopProductRow(
                    rank: e.key + 1,
                    product: e.value,
                    formatCurrency: formatCurrency,
                    showProfit: false)),
        ],
      ),
    );
  }
}

// ======================================================================
// TAB 2: LỢI NHUẬN
// ======================================================================
class _ProfitTab extends StatelessWidget {
  final ReportState state;
  final String Function(int) formatCurrency;

  const _ProfitTab({required this.state, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final marginPct = state.profitMargin.toStringAsFixed(1);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (state.hasMissingCostData)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF7ED),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFF59E0B)),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    color: Color(0xFFF59E0B), size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Một số đơn hàng cũ chưa có dữ liệu giá vốn — lợi nhuận có thể thấp hơn thực tế.',
                    style: GoogleFonts.inter(
                        fontSize: 12, color: const Color(0xFF92400E)),
                  ),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Lợi nhuận gộp',
                value: formatCurrency(state.totalProfit),
                icon: Icons.trending_up_rounded,
                color: state.totalProfit >= 0
                    ? const Color(0xFF10B981)
                    : const Color(0xFFEF4444),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Biên LN',
                value: '$marginPct%',
                icon: Icons.percent_rounded,
                color: const Color(0xFF8B5CF6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          label: 'Doanh thu (cùng kỳ)',
          value: formatCurrency(state.totalRevenue),
          icon: Icons.payments_outlined,
          color: const Color(0xFF0058A7),
          fullWidth: true,
        ),
        const SizedBox(height: 20),

        // Profit bar chart
        _SectionHeader('Lợi nhuận theo sản phẩm'),
        const SizedBox(height: 8),
        if (state.topProducts.isEmpty)
          _EmptyState('Không có dữ liệu lợi nhuận\ntrong kỳ này')
        else
          ...state.topProducts.asMap().entries.map((e) => _TopProductRow(
                rank: e.key + 1,
                product: e.value,
                formatCurrency: formatCurrency,
                showProfit: true,
              )),
      ],
    );
  }
}

// ======================================================================
// TAB 3: CÔNG NỢ
// ======================================================================
class _DebtTab extends StatelessWidget {
  final ReportState state;
  final String Function(int) formatCurrency;

  const _DebtTab({required this.state, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    final avgDebt = state.debtCustomerCount > 0
        ? state.totalDebt ~/ state.debtCustomerCount
        : 0;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryCard(
                label: 'Tổng công nợ',
                value: formatCurrency(state.totalDebt),
                icon: Icons.assignment_late_outlined,
                color: const Color(0xFFEF4444),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryCard(
                label: 'Số khách nợ',
                value: '${state.debtCustomerCount}',
                icon: Icons.people_outline,
                color: const Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _SummaryCard(
          label: 'Nợ trung bình / khách',
          value: formatCurrency(avgDebt),
          icon: Icons.person_outline_rounded,
          color: const Color(0xFF0058A7),
          fullWidth: true,
        ),
        const SizedBox(height: 20),

        _SectionHeader('Top khách nợ nhiều nhất'),
        const SizedBox(height: 8),
        if (state.topDebtCustomers.isEmpty)
          _EmptyState('Tuyệt vời! Không có công nợ nào.')
        else
          ...state.topDebtCustomers.asMap().entries.map((e) {
            final customer = e.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${e.key + 1}',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFFEF4444),
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: const Color(0xFF1E293B)),
                        ),
                        Text(
                          customer.phone,
                          style: GoogleFonts.inter(
                              fontSize: 12, color: const Color(0xFF64748B)),
                        ),
                        Text(
                          '${customer.invoiceCount} hóa đơn',
                          style: GoogleFonts.inter(
                              fontSize: 12, color: const Color(0xFF94A3B8)),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formatCurrency(customer.totalDebt),
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: const Color(0xFFEF4444),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

// ======================================================================
// TAB 4: TỒN KHO
// ======================================================================
class _StockTab extends StatelessWidget {
  final ReportState state;
  final String Function(int) formatCurrency;

  const _StockTab({required this.state, required this.formatCurrency});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _SummaryCard(
          label: 'Giá trị tồn kho',
          value: formatCurrency(state.totalStockValue),
          icon: Icons.inventory_2_outlined,
          color: const Color(0xFF0058A7),
          fullWidth: true,
        ),
        const SizedBox(height: 20),

        if (state.lowStockItems.isNotEmpty) ...[
          _SectionHeader(
            'Sắp hết hàng (${state.lowStockItems.length})',
            color: const Color(0xFFEF4444),
            icon: Icons.warning_amber_rounded,
          ),
          const SizedBox(height: 8),
          ...state.lowStockItems
              .map((item) => _StockRow(item: item, formatCurrency: formatCurrency, isAlert: true)),
          const SizedBox(height: 20),
        ],

        _SectionHeader('Tất cả hàng hóa (${state.allStockItems.length})'),
        const SizedBox(height: 8),
        if (state.allStockItems.isEmpty)
          _EmptyState('Chưa có sản phẩm/nguyên liệu nào')
        else
          ...state.allStockItems
              .map((item) => _StockRow(item: item, formatCurrency: formatCurrency)),
      ],
    );
  }
}

// ======================================================================
// SHARED WIDGETS
// ======================================================================

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool fullWidth;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.inter(
                      fontSize: 12, color: const Color(0xFF64748B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    fontSize: fullWidth ? 20 : 16,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final Color? color;
  final IconData? icon;

  const _SectionHeader(this.title, {this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: color ?? const Color(0xFF64748B)),
          const SizedBox(width: 6),
        ],
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: color ?? const Color(0xFF64748B),
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;
  const _EmptyState(this.message);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      alignment: Alignment.center,
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: GoogleFonts.inter(
            fontSize: 14, color: const Color(0xFF94A3B8), height: 1.6),
      ),
    );
  }
}

class _TopProductRow extends StatelessWidget {
  final int rank;
  final TopProduct product;
  final String Function(int) formatCurrency;
  final bool showProfit;

  const _TopProductRow({
    required this.rank,
    required this.product,
    required this.formatCurrency,
    required this.showProfit,
  });

  @override
  Widget build(BuildContext context) {
    final rankColors = [
      const Color(0xFFFFD700),
      const Color(0xFF94A3B8),
      const Color(0xFFCD7F32),
    ];
    final rankColor =
        rank <= 3 ? rankColors[rank - 1] : const Color(0xFFCBD5E1);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: rankColor.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$rank',
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  color: rank <= 3 ? rankColor : const Color(0xFF94A3B8),
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: const Color(0xFF1E293B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Đã bán: ${product.totalQuantity} • DT: ${formatCurrency(product.totalRevenue)}',
                  style: GoogleFonts.inter(
                      fontSize: 12, color: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          if (showProfit)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formatCurrency(product.totalProfit),
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: product.totalProfit >= 0
                        ? const Color(0xFF10B981)
                        : const Color(0xFFEF4444),
                  ),
                ),
                Text(
                  'lợi nhuận',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: const Color(0xFF94A3B8)),
                ),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${product.totalQuantity}',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: const Color(0xFF0058A7),
                  ),
                ),
                Text(
                  'đã bán',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: const Color(0xFF94A3B8)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _StockRow extends StatelessWidget {
  final StockItem item;
  final String Function(int) formatCurrency;
  final bool isAlert;

  const _StockRow(
      {required this.item, required this.formatCurrency, this.isAlert = false});

  @override
  Widget build(BuildContext context) {
    final color =
        item.isLowStock ? const Color(0xFFEF4444) : const Color(0xFF0058A7);
    final typeLabel = item.itemType == 'material' ? 'NL' : 'SP';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: item.isLowStock
              ? const Color(0xFFFCA5A5)
              : const Color(0xFFE2E8F0),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              typeLabel,
              style: GoogleFonts.inter(
                  fontSize: 11, fontWeight: FontWeight.w700, color: color),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.inter(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      color: const Color(0xFF1E293B)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  'Tồn: ${item.stock} • Giá trị: ${formatCurrency(item.stockValue)}',
                  style: GoogleFonts.inter(
                      fontSize: 11, color: const Color(0xFF64748B)),
                ),
              ],
            ),
          ),
          if (item.isLowStock)
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFEF4444), size: 18),
        ],
      ),
    );
  }
}

// ======================================================================
// CHART WIDGET
// ======================================================================

class _RevenueChart extends StatelessWidget {
  final List<DailyRevenue> dailyRevenues;
  const _RevenueChart({required this.dailyRevenues});

  @override
  Widget build(BuildContext context) {
    if (dailyRevenues.isEmpty) {
      return Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: Text('Không có dữ liệu',
              style: TextStyle(color: Color(0xFF94A3B8))),
        ),
      );
    }

    final maxY = dailyRevenues
        .map((d) => d.revenue.toDouble())
        .reduce((a, b) => a > b ? a : b);
    final effectiveMax = maxY == 0 ? 100.0 : maxY * 1.2;

    // Chỉ hiển thị tối đa 15 bars để không quá chật
    final displayData = dailyRevenues.length > 15
        ? dailyRevenues.sublist(dailyRevenues.length - 15)
        : dailyRevenues;

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: BarChart(
        BarChartData(
          maxY: effectiveMax,
          minY: 0,
          barGroups: displayData.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value.revenue.toDouble(),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1D4ED8), Color(0xFF0058A7)],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                  width: displayData.length > 10 ? 10 : 18,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(4)),
                ),
              ],
            );
          }).toList(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (_) => FlLine(
              color: const Color(0xFFE2E8F0),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 48,
                getTitlesWidget: (value, meta) {
                  if (value == 0) return const SizedBox.shrink();
                  String label;
                  if (value >= 1000000) {
                    label = '${(value / 1000000).toStringAsFixed(0)}M';
                  } else if (value >= 1000) {
                    label = '${(value / 1000).toStringAsFixed(0)}K';
                  } else {
                    label = value.toInt().toString();
                  }
                  return Text(label,
                      style: GoogleFonts.inter(
                          fontSize: 10, color: const Color(0xFF94A3B8)));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= displayData.length) {
                    return const SizedBox.shrink();
                  }
                  final date = displayData[idx].date;
                  // Hiển thị ngày, bỏ qua một số để không chồng nhau
                  if (displayData.length > 8 && idx % 3 != 0) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    '${date.day}/${date.month}',
                    style: GoogleFonts.inter(
                        fontSize: 10, color: const Color(0xFF94A3B8)),
                  );
                },
              ),
            ),
          ),
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final revenue = rod.toY.toInt();
                final date = displayData[group.x].date;
                String label;
                if (revenue >= 1000000) {
                  label = '${(revenue / 1000000).toStringAsFixed(1)}M đ';
                } else if (revenue >= 1000) {
                  label = '${(revenue / 1000).toStringAsFixed(0)}K đ';
                } else {
                  label = '$revenue đ';
                }
                return BarTooltipItem(
                  '${date.day}/${date.month}\n$label',
                  GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
