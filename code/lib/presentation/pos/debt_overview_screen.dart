import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/presentation/pos/debt_customer_detail_screen.dart';

class DebtCustomer {
  final String name;
  final String phone;
  final int totalDebt;
  final int unpaidInvoiceCount;
  final List<Order> orders;

  DebtCustomer({
    required this.name,
    required this.phone,
    required this.totalDebt,
    required this.unpaidInvoiceCount,
    required this.orders,
  });
}

class DebtOverviewScreen extends ConsumerStatefulWidget {
  const DebtOverviewScreen({super.key});

  @override
  ConsumerState<DebtOverviewScreen> createState() => _DebtOverviewScreenState();
}

class _DebtOverviewScreenState extends ConsumerState<DebtOverviewScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _sortBy = 'debt_desc'; // debt_desc, debt_asc, name_asc

  @override
  void initState() {
    super.initState();
    // Auto refresh orders when entering the screen, so newly created debts
    // (from POS checkout) or debt collections made elsewhere show up immediately.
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
    return NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(amount).trim();
  }

  List<DebtCustomer> _getGroupedDebts(List<Order> orders) {
    // 1. Filter orders: remainingAmount > 0 and orderType is sale (avoid debt_collection duplication)
    final debtOrders = orders.where((o) => o.remainingAmount > 0 && o.orderType == 'sale').toList();

    // 2. Group by phone. Customers without phone (Khách lẻ or walk-in customers
    // with no phone) are grouped by name instead, so distinct no-phone
    // customers are NOT merged together.
    final Map<String, List<Order>> grouped = {};
    for (final order in debtOrders) {
      final phone = order.customerPhone.trim();
      final key = phone.isNotEmpty ? phone : 'name:${order.customerName.trim()}';
      grouped.putIfAbsent(key, () => []).add(order);
    }

    // 3. Convert to DebtCustomer
    final List<DebtCustomer> customers = [];
    grouped.forEach((key, customerOrders) {
      final firstOrder = customerOrders.first;
      final totalDebt = customerOrders.fold<int>(0, (sum, o) => sum + o.remainingAmount);
      customers.add(
        DebtCustomer(
          name: firstOrder.customerName,
          phone: firstOrder.customerPhone.trim(),
          totalDebt: totalDebt,
          unpaidInvoiceCount: customerOrders.length,
          orders: customerOrders,
        ),
      );
    });

    // 4. Apply search filter
    var filtered = customers.where((c) {
      final nameMatches = c.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final phoneMatches = c.phone.contains(_searchQuery);
      return nameMatches || phoneMatches;
    }).toList();

    // 5. Apply sorting
    if (_sortBy == 'debt_desc') {
      filtered.sort((a, b) => b.totalDebt.compareTo(a.totalDebt));
    } else if (_sortBy == 'debt_asc') {
      filtered.sort((a, b) => a.totalDebt.compareTo(b.totalDebt));
    } else if (_sortBy == 'name_asc') {
      filtered.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderHistoryNotifierProvider);
    final customers = _getGroupedDebts(orderState.orders);
    
    // Calculate total system debt
    final totalSystemDebt = orderState.orders
        .where((o) => o.remainingAmount > 0 && o.orderType == 'sale')
        .fold<int>(0, (sum, o) => sum + o.remainingAmount);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0058A7)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Tổng hợp Công nợ',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0058A7),
          ),
        ),
      ),
      body: Column(
        children: [
          // Total System Debt Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE2E8F0), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withOpacity(0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TỔNG NỢ TOÀN HỆ THỐNG',
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF64748B),
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _formatCurrency(totalSystemDebt),
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.people, size: 14, color: Color(0xFFEF4444)),
                          const SizedBox(width: 4),
                          Text(
                            '${customers.length} khách nợ',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFFEF4444),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),

          // Search & Sort bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        const Icon(Icons.search, color: Color(0xFF94A3B8), size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (val) {
                              setState(() {
                                _searchQuery = val;
                              });
                            },
                            style: GoogleFonts.inter(fontSize: 14),
                            decoration: const InputDecoration(
                              hintText: 'Tìm theo tên, SĐT...',
                              border: InputBorder.none,
                              isDense: true,
                              hintStyle: TextStyle(color: Color(0xFF94A3B8)),
                            ),
                          ),
                        ),
                        if (_searchQuery.isNotEmpty)
                          GestureDetector(
                            onTap: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            child: const Icon(Icons.close, color: Color(0xFF94A3B8), size: 16),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Sort Dropdown button
                Container(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: DropdownButton<String>(
                    value: _sortBy,
                    underline: const SizedBox(),
                    icon: const Icon(Icons.sort, color: Color(0xFF0058A7)),
                    items: [
                      DropdownMenuItem(
                        value: 'debt_desc',
                        child: Text('Nợ nhiều nhất', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                      DropdownMenuItem(
                        value: 'debt_asc',
                        child: Text('Nợ ít nhất', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                      DropdownMenuItem(
                        value: 'name_asc',
                        child: Text('Tên A-Z', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _sortBy = val;
                        });
                      }
                    },
                  ),
                )
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Customer List
          Expanded(
            child: orderState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : customers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.assignment_turned_in_outlined, size: 64, color: const Color(0xFF94A3B8)),
                            const SizedBox(height: 16),
                            Text(
                              'Không tìm thấy khách hàng nào',
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () async {
                          await ref.read(orderHistoryNotifierProvider.notifier).loadOrders();
                        },
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            final customer = customers[index];
                            final initials = customer.name.isNotEmpty
                                ? customer.name.trim().split(' ').last.substring(0, 1).toUpperCase()
                                : '?';

                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DebtCustomerDetailScreen(
                                          customerName: customer.name,
                                          customerPhone: customer.phone,
                                        ),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.all(16),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Row(
                                      children: [
                                        // Initials Avatar
                                        CircleAvatar(
                                          radius: 20,
                                          backgroundColor: const Color(0xFFEFF6FF),
                                          child: Text(
                                            initials,
                                            style: GoogleFonts.inter(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0058A7),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                customer.name,
                                                style: GoogleFonts.inter(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(0xFF1E293B),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  const Icon(Icons.phone_outlined, size: 12, color: Color(0xFF64748B)),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    customer.phone,
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12,
                                                      color: const Color(0xFF64748B),
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '•',
                                                    style: TextStyle(color: Colors.grey[400]),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    '${customer.unpaidInvoiceCount} hóa đơn',
                                                    style: GoogleFonts.inter(
                                                      fontSize: 12,
                                                      color: const Color(0xFF0058A7),
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              _formatCurrency(customer.totalDebt),
                                              style: GoogleFonts.inter(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w800,
                                                color: const Color(0xFFEF4444),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              'Chưa trả',
                                              style: GoogleFonts.inter(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w500,
                                                color: const Color(0xFF94A3B8),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 4),
                                        const Icon(
                                          Icons.chevron_right,
                                          color: Color(0xFF94A3B8),
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
