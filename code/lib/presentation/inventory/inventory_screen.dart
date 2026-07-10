import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/product.dart' as mat_entity;
import 'package:kiotpro_pos/presentation/inventory/create_import_receipt_screen.dart';
import 'package:kiotpro_pos/presentation/inventory/inventory_notifier.dart';
import 'package:kiotpro_pos/presentation/inventory/import_history_screen.dart';
import 'package:kiotpro_pos/presentation/inventory/import_receipt_detail_screen.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  final int shopId;

  const InventoryScreen({required this.shopId, super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String _historyFilter = 'today'; // 'today', 'yesterday', '7days', 'custom'
  DateTimeRange? _customDateRange;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
    });
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0)
        .format(amount)
        .trim();
  }

  Widget _buildFilterChips() {
    final chipLabels = {
      'today': 'Hôm nay',
      'yesterday': 'Hôm qua',
      '7days': '7 ngày',
      'custom': _customDateRange != null
          ? '${DateFormat('dd/MM').format(_customDateRange!.start)} - ${DateFormat('dd/MM').format(_customDateRange!.end)}'
          : 'Khác',
    };

    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: chipLabels.entries.map((entry) {
          final isSelected = _historyFilter == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(
                entry.value,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF0058A7),
              backgroundColor: const Color(0xFFF1F5F9),
              checkmarkColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? const Color(0xFF0058A7) : Colors.transparent,
                ),
              ),
              onSelected: (selected) async {
                if (selected) {
                  if (entry.key == 'custom') {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2020),
                      lastDate: DateTime.now().add(const Duration(days: 1)),
                      initialDateRange: _customDateRange,
                      builder: (context, child) {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            colorScheme: const ColorScheme.light(
                              primary: Color(0xFF0058A7),
                              onPrimary: Colors.white,
                              onSurface: Color(0xFF0B1C30),
                            ),
                          ),
                          child: child!,
                        );
                      },
                    );
                    if (picked != null) {
                      setState(() {
                        _historyFilter = 'custom';
                        _customDateRange = picked;
                      });
                    }
                  } else {
                    setState(() {
                      _historyFilter = entry.key;
                    });
                  }
                }
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyStateHistory() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy phiếu nhập nào',
            style: GoogleFonts.inter(color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(ImportReceipt receipt) {
    Color getStatusColor(String status) {
      switch (status) {
        case 'completed':
          return const Color(0xFF1E7E34);
        case 'partial_cancelled':
          return const Color(0xFFED6C02);
        case 'cancelled':
          return const Color(0xFFBA1A1A);
        default:
          return const Color(0xFF64748B);
      }
    }

    String getStatusLabel(String status) {
      switch (status) {
        case 'completed':
          return 'Hoàn thành';
        case 'partial_cancelled':
          return 'Hủy một phần';
        case 'cancelled':
          return 'Đã hủy';
        default:
          return status;
      }
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImportReceiptDetailScreen(receipt: receipt, shopId: widget.shopId),
          ),
        ).then((_) {
          ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
          ref.read(inventoryNotifierProvider(widget.shopId).notifier).refresh();
          ref.read(posNotifierProvider.notifier).loadProducts();
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  receipt.receiptCode,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0058A7),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: getStatusColor(receipt.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    getStatusLabel(receipt.status),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: getStatusColor(receipt.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              receipt.supplier ?? 'Không có nhà cung cấp',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0B1C30),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm - dd/MM/yyyy').format(receipt.receiptDate),
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${receipt.items.length} mặt hàng',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
                Text(
                  '${_formatCurrency(receipt.totalAmount)} đ',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(inventoryNotifierProvider(widget.shopId));
    final notifier = ref.read(inventoryNotifierProvider(widget.shopId).notifier);
    final historyState = ref.watch(importHistoryNotifierProvider(widget.shopId));

    final filteredReceipts = historyState.receipts.where((receipt) {
      final date = receipt.receiptDate;
      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);
      final yesterdayStart = todayStart.subtract(const Duration(days: 1));
      final sevenDaysAgoStart = todayStart.subtract(const Duration(days: 7));

      switch (_historyFilter) {
        case 'today':
          return date.isAfter(todayStart) || date.isAtSameMomentAs(todayStart);
        case 'yesterday':
          return (date.isAfter(yesterdayStart) || date.isAtSameMomentAs(yesterdayStart)) &&
                 date.isBefore(todayStart);
        case '7days':
          return date.isAfter(sevenDaysAgoStart) || date.isAtSameMomentAs(sevenDaysAgoStart);
        case 'custom':
          if (_customDateRange != null) {
            final start = DateTime(_customDateRange!.start.year, _customDateRange!.start.month, _customDateRange!.start.day);
            final end = DateTime(_customDateRange!.end.year, _customDateRange!.end.month, _customDateRange!.end.day, 23, 59, 59);
            return (date.isAfter(start) || date.isAtSameMomentAs(start)) &&
                   (date.isBefore(end) || date.isAtSameMomentAs(end));
          }
          return true;
        default:
          return true;
      }
    }).toList();

    return Stack(
      children: [
        Column(
          children: [
            // ── Header ──────────────────────────────────────────
            Container(
              height: kToolbarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Quản lý kho hàng',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0058A7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              CreateImportReceiptScreen(shopId: widget.shopId),
                        ),
                      ).then((_) {
                        notifier.refresh();
                        ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
                        ref.read(posNotifierProvider.notifier).loadProducts();
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0058A7),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    icon: const Icon(Icons.add, size: 18, color: Colors.white),
                    label: Text(
                      'Tạo phiếu',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh, color: Color(0xFF0058A7)),
                    onPressed: () {
                      notifier.refresh();
                      ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Summary cards ────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Theo dõi nguyên vật liệu và hàng hóa trong kho',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Tổng mặt hàng',
                          '${state.totalMaterials + state.totalProducts} loại',
                          Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Sắp hết hàng',
                          '${state.runningLowItems} mặt hàng',
                          Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSummaryCard(
                          'Nhập trong tháng',
                          '${state.importsThisMonth} đợt',
                          Colors.green,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSummaryCard(
                          'Giá trị tồn kho',
                          _formatCurrency(state.inventoryValue),
                          Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
            const Divider(height: 1),

            // ── Material & Product list with tabs ────────────────────────────────────
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : DefaultTabController(
                      length: 3,
                      child: Column(
                        children: [
                          Container(
                            color: Colors.white,
                            child: TabBar(
                              labelColor: const Color(0xFF0058A7),
                              unselectedLabelColor: const Color(0xFF64748B),
                              indicatorColor: const Color(0xFF0058A7),
                              indicatorSize: TabBarIndicatorSize.tab,
                              labelStyle: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                              tabs: const [
                                Tab(text: 'Lịch sử nhập'),
                                Tab(text: 'Nguyên liệu'),
                                Tab(text: 'Hàng hóa'),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: TabBarView(
                              children: [
                                // Import History Tab
                                Column(
                                  children: [
                                    _buildFilterChips(),
                                    const Divider(height: 1),
                                    Expanded(
                                      child: historyState.isLoading
                                          ? const Center(child: CircularProgressIndicator())
                                          : filteredReceipts.isEmpty
                                              ? _buildEmptyStateHistory()
                                              : ListView.separated(
                                                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                                                  itemCount: filteredReceipts.length,
                                                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                                                  itemBuilder: (context, index) {
                                                    return _buildReceiptCard(filteredReceipts[index]);
                                                  },
                                                ),
                                    ),
                                  ],
                                ),
                                // Material Tab
                                state.materials.isEmpty
                                    ? _buildEmptyState('Chưa có nguyên liệu nào')
                                    : ListView.separated(
                                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                                        itemCount: state.materials.length,
                                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                                        itemBuilder: (context, index) =>
                                            _buildMaterialCard(state.materials[index]),
                                      ),
                                // Product Tab
                                state.products.isEmpty
                                    ? _buildEmptyState('Chưa có hàng hóa nào')
                                    : ListView.separated(
                                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                                        itemCount: state.products.length,
                                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                                        itemBuilder: (context, index) =>
                                            _buildProductCard(state.products[index]),
                                      ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMaterialCard(mat_entity.Material material) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  material.name,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'SKU: ${material.sku}',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'Tồn: ${material.stock} ${material.unit}',
              style: GoogleFonts.inter(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF475569),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductCard(mat_entity.Product product) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'SKU: ${product.sku}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                    if (product.isRecipeRequired) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Có công thức',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF3B82F6),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Tồn: ${product.stock} ${product.unit ?? "cái"}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF475569),
                  ),
                ),
              ),
              if (product.isRecipeRequired) ...[
                const SizedBox(height: 4),
                Text(
                  'Sản xuất tối đa: ${product.recipeCapacity}',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            message,
            style: GoogleFonts.inter(
              fontSize: 15,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Nhấn "Tạo phiếu nhập" để bắt đầu',
            style: GoogleFonts.inter(
              fontSize: 13,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
