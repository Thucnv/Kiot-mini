import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_notifier.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_state.dart';
import 'package:kiotpro_pos/presentation/pos/past_order_detail_screen.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearching = false;
  bool _isPoppingWithResult = false;

  @override
  void initState() {
    super.initState();
    _isPoppingWithResult = false; // Reset flag
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    
    // Auto load orders when entering the screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderHistoryNotifierProvider.notifier).loadOrders();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0)
        .format(amount).trim();
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('HH:mm - dd/MM/yyyy').format(dateTime);
  }

  bool _isSameDay(DateTime d1, DateTime d2) {
    return d1.year == d2.year && d1.month == d2.month && d1.day == d2.day;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(orderHistoryNotifierProvider);
    final notifier = ref.read(orderHistoryNotifierProvider.notifier);

    // 1. Filtering by Date
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final sevenDaysAgo = today.subtract(const Duration(days: 7));

    var filteredOrders = state.orders.where((order) {
      // Date Filter
      if (state.selectedFilter == 'Hôm nay') {
        if (!_isSameDay(order.createdAt, today)) return false;
      } else if (state.selectedFilter == 'Hôm qua') {
        if (!_isSameDay(order.createdAt, yesterday)) return false;
      } else if (state.selectedFilter == '7 ngày qua') {
        if (order.createdAt.isBefore(sevenDaysAgo)) return false;
      } else if (state.selectedFilter == 'Khác') {
        if (state.customStartDate != null && state.customEndDate != null) {
          if (order.createdAt.isBefore(state.customStartDate!) || order.createdAt.isAfter(state.customEndDate!)) {
            return false;
          }
        }
      }

      // Search Filter
      if (state.searchQuery.isNotEmpty) {
        final query = state.searchQuery.toLowerCase();
        bool matchesId = InvoiceUtils.formatInvoiceNo(order.id, order.createdAt).toLowerCase().contains(query);
        if (order.orderType == 'debt_collection' && order.parentOrderId != null) {
          final parentIndex = state.orders.indexWhere((o) => o.id == order.parentOrderId);
          final parentInvoiceNo = parentIndex != -1 
              ? InvoiceUtils.formatInvoiceNo(order.parentOrderId!, state.orders[parentIndex].createdAt)
              : 'HD-${order.parentOrderId.toString().padLeft(5, '0')}';
          if (parentInvoiceNo.toLowerCase().contains(query)) {
            matchesId = true;
          }
        }
        final matchesCustomer = order.customerName.toLowerCase().contains(query);
        final matchesPhone = order.customerPhone.contains(query);
        if (!matchesId && !matchesCustomer && !matchesPhone) return false;
      }

      return true;
    }).toList();

    // 2. Sorting
    if (state.sortOrder == 'Mới nhất') {
      filteredOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } else if (state.sortOrder == 'Cũ nhất') {
      filteredOrders.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } else if (state.sortOrder == 'Giá cao nhất') {
      filteredOrders.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
    } else if (state.sortOrder == 'Giá thấp nhất') {
      filteredOrders.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
    }

    final salesOrders = filteredOrders.where((o) => o.orderType != 'debt_collection').toList();
    int totalAmount = salesOrders.fold(0, (sum, o) => sum + o.totalAmount);
    int totalCount = salesOrders.length;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && !_isPoppingWithResult) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          centerTitle: false,
          automaticallyImplyLeading: false, // Bỏ nút back/menu
          title: _isSearching
              ? TextField(
                  controller: _searchController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Tìm mã đơn, tên, sđt...',
                    border: InputBorder.none,
                  ),
                  onChanged: (value) => notifier.setSearchQuery(value),
                )
              : Text(
                  'Lịch sử thanh toán',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0058A7),
                  ),
                ),
          actions: [
            IconButton(
              icon: Icon(_isSearching ? Icons.close : Icons.search, color: const Color(0xFF475569)),
              onPressed: () {
                setState(() => _isSearching = !_isSearching);
                if (!_isSearching) {
                  _searchController.clear();
                  notifier.setSearchQuery('');
                }
              },
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.filter_list, color: Color(0xFF475569)),
              onSelected: (value) => notifier.setSortOrder(value),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'Mới nhất', child: Text('Mới nhất')),
                const PopupMenuItem(value: 'Cũ nhất', child: Text('Cũ nhất')),
                const PopupMenuItem(value: 'Giá cao nhất', child: Text('Giá cao nhất')),
                const PopupMenuItem(value: 'Giá thấp nhất', child: Text('Giá thấp nhất')),
              ],
            ),
          ],
        ),
        body: Column(
          children: [
            // Date Filter Chips
            Container(
              height: 50,
              color: Colors.white,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _buildFilterChip('Hôm nay', state.selectedFilter, notifier),
                  const SizedBox(width: 8),
                  _buildFilterChip('Hôm qua', state.selectedFilter, notifier),
                  const SizedBox(width: 8),
                  _buildFilterChip('7 ngày qua', state.selectedFilter, notifier),
                  const SizedBox(width: 8),
                  _buildFilterChip('Khác', state.selectedFilter, notifier, showDatePicker: () => _showCustomDateRangePicker(state, notifier)),
                ],
              ),
            ),
            const Divider(height: 1),
            // Summary Cards
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: _buildSummaryCard('TỔNG HÓA ĐƠN', _formatCurrency(totalAmount), 'đ'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSummaryCard('SỐ LƯỢNG', totalCount.toString(), 'đơn'),
                  ),
                ],
              ),
            ),
            // Section Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                children: [
                  Text(
                    'Lịch sử giao dịch',
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0B1C30),
                    ),
                  ),
                ],
              ),
            ),
            // Orders List
            Expanded(
              child: state.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredOrders.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: filteredOrders.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final order = filteredOrders[index];
                            return _buildOrderCard(order);
                          },
                        ),
            ),
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 1, // "Hóa đơn" is index 1 now (out of 5)
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF0058A7),
          unselectedItemColor: const Color(0xFF64748B),
          selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
          unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
          onTap: (index) {
            if (index == 0) { // Bán hàng
              _isPoppingWithResult = true;
              Navigator.pop(context, 0);
            } else if (index == 2) { // Sản phẩm
              _isPoppingWithResult = true;
              Navigator.pop(context, 2);
            } else if (index == 3) { // Kho
              _isPoppingWithResult = true;
              Navigator.pop(context, 3);
            } else if (index == 4) { // Thêm
              _isPoppingWithResult = true;
              Navigator.pop(context, 4);
            }
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Bán hàng'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Hóa đơn'),
            BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Sản phẩm'),
            BottomNavigationBarItem(icon: Icon(Icons.warehouse_outlined), label: 'Kho'),
            BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'Thêm'),
          ],
        ),
      ),
    );
  }

  void _showCustomDateRangePicker(OrderHistoryState state, OrderHistoryNotifier notifier) async {
    final DateTime? firstDate = await showDatePicker(
      context: context,
      initialDate: state.customStartDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Chọn ngày bắt đầu',
    );

    if (firstDate != null && mounted) {
      final DateTime? lastDate = await showDatePicker(
        context: context,
        initialDate: state.customEndDate ?? firstDate,
        firstDate: firstDate,
        lastDate: DateTime.now(),
        helpText: 'Chọn ngày kết thúc',
      );

      if (lastDate != null && mounted) {
        // Validate: date range should not exceed 1 year
        final difference = lastDate.difference(firstDate);
        if (difference.inDays > 365) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Khoảng thời gian không được quá 1 năm'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        notifier.setCustomDateRange(firstDate, lastDate);
        notifier.setFilter('Khác');
      }
    }
  }

  Widget _buildFilterChip(String label, String currentFilter, OrderHistoryNotifier notifier, {VoidCallback? showDatePicker}) {
    final isSelected = currentFilter == label;
    final state = ref.watch(orderHistoryNotifierProvider);
    
    String displayLabel = label;
    if (label == 'Khác' && state.customStartDate != null && state.customEndDate != null) {
      displayLabel = '${DateFormat('dd/MM').format(state.customStartDate!)} - ${DateFormat('dd/MM').format(state.customEndDate!)}';
    }
    
    return GestureDetector(
      onTap: () {
        if (label == 'Khác' && showDatePicker != null) {
          showDatePicker();
        } else {
          notifier.setFilter(label);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0058A7) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0058A7) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              displayLabel,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? Colors.white : const Color(0xFF64748B),
              ),
            ),
            if (label == 'Khác' && isSelected) ...[
              const SizedBox(width: 4),
              const Icon(Icons.edit, size: 14, color: Colors.white),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String unit) {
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0058A7),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_outlined, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('Không có đơn hàng nào phù hợp', style: GoogleFonts.inter(color: const Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildOrderCard(Order order) {
    final isDebtCollection = order.orderType == 'debt_collection';
    
    return InkWell(
      onTap: () {
        if (isDebtCollection) {
          // If it's a debt collection record, maybe navigate to a simple detail or the parent
          // For now, let's just navigate to the parent order if available
          if (order.parentOrderId != null) {
            final state = ref.read(orderHistoryNotifierProvider);
            final parent = state.orders.firstWhere((o) => o.id == order.parentOrderId);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PastOrderDetailScreen(order: parent),
              ),
            );
          }
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PastOrderDetailScreen(order: order),
            ),
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: isDebtCollection ? [BoxShadow(color: Colors.blue.withValues(alpha: 0.05), blurRadius: 4, spreadRadius: 1)] : null,
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                  builder: (context) {
                    String label;
                    if (isDebtCollection && order.parentOrderId != null) {
                      final historyState = ref.read(orderHistoryNotifierProvider);
                      final parentIndex = historyState.orders.indexWhere((o) => o.id == order.parentOrderId);
                      final parentNo = parentIndex != -1 
                          ? InvoiceUtils.formatInvoiceNo(order.parentOrderId!, historyState.orders[parentIndex].createdAt)
                          : 'HD-${order.parentOrderId.toString().padLeft(5, '0')}';
                      label = 'THU NỢ $parentNo';
                    } else {
                      label = InvoiceUtils.formatInvoiceNo(order.id, order.createdAt);
                    }
                    return Text(
                      label,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: isDebtCollection ? const Color(0xFF059669) : const Color(0xFF0058A7),
                      ),
                    );
                  }
                ),
                Text(
                  _formatCurrency(order.totalAmount),
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order.customerName.isEmpty ? 'Khách lẻ' : order.customerName,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
                Text(
                  _formatDateTime(order.createdAt),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildStatusBadge(order.paymentStatus),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    String label;
    IconData? icon;

    switch (status) {
      case 'paid':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        label = 'Hoàn thành';
        icon = Icons.check_circle_outline;
        break;
      case 'fully_collected':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        label = 'Đã thu đủ';
        icon = Icons.assignment_turned_in_rounded;
        break;
      case 'partial':
        bg = const Color(0xFFE3F2FD);
        text = const Color(0xFF0D47A1);
        label = 'Tạm ứng';
        icon = Icons.payment_outlined;
        break;
      default:
        bg = const Color(0xFFFEF3E7);
        text = const Color(0xFFE65100);
        label = 'Nợ';
        icon = Icons.access_time;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: text),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ],
      ),
    );
  }
}
