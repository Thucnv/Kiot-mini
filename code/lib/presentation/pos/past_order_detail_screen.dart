import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/entities/product.dart' as ent;
import 'package:kiotpro_pos/presentation/pos/debt_payment_screen.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/presentation/pos/receipt_print_screen.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';

class PastOrderDetailScreen extends ConsumerStatefulWidget {
  final Order order;

  const PastOrderDetailScreen({super.key, required this.order});

  @override
  ConsumerState<PastOrderDetailScreen> createState() => _PastOrderDetailScreenState();
}

class _PastOrderDetailScreenState extends ConsumerState<PastOrderDetailScreen> {
  Map<int, ent.Product?> _productCache = {};

  @override
  void initState() {
    super.initState();
    // Force portrait orientation when entering this screen
    Future.microtask(() {
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    });
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    final db = ref.read(appDatabaseProvider);
    final productIds = widget.order.items.map((item) => item.productId).toSet();
    final products = await (db.select(db.products)..where((p) => p.id.isIn(productIds))).get();
    final images = await (db.select(db.productImages)..where((i) => i.productId.isIn(productIds))).get();
    
    final imageMap = <int, List<String>>{};
    for (final image in images) {
      imageMap.putIfAbsent(image.productId, () => []);
      imageMap[image.productId]!.add(image.imagePath);
    }
    
    setState(() {
      for (final product in products) {
        _productCache[product.id] = ent.Product(
          id: product.id,
          name: product.name,
          sku: product.sku,
          price: product.price,
          unit: product.unit,
          imagePaths: imageMap[product.id] ?? [],
          createdAt: product.createdAt,
          updatedAt: product.updatedAt,
        );
      }
    });
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(amount);
  }

  String _formatDateTime(DateTime dateTime) {
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    // Watch state to get live updates for this order
    final state = ref.watch(orderHistoryNotifierProvider);
    final currentOrder = state.orders.firstWhere((o) => o.id == widget.order.id, orElse: () => widget.order);

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          // Check if we should return to landscape or stay portrait
          // Usually history is portrait, but its parent might be landscape
          // For now, let's assume it returns to the history list which is portrait
          // But wait, the bottom nav screens are portrait.
          // The ONLY landscape screen is POSScreen.
        }
      },
      child: Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0058A7)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Chi tiết hóa đơn',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0058A7)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Color(0xFF0058A7)),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReceiptPrintScreen(
                    order: currentOrder,
                    returnToLandscape: false,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Order Status Card
                  _buildDesignCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Hóa đơn ${InvoiceUtils.formatInvoiceNo(currentOrder.id, currentOrder.createdAt)}', 
                                 style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                            const Icon(Icons.copy, size: 16, color: Color(0xFF717784)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Color(0xFF717784)),
                            const SizedBox(width: 6),
                            Text(
                              _formatDateTime(currentOrder.createdAt),
                              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF717784)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildStatusBadge(currentOrder.paymentStatus),
                      ],
                    ),
                  ),
                  
                  // Customer Info Card
                  _buildDesignCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: const Color(0xFFE3F2FD), borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.person, color: Color(0xFF0058A7), size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('KHÁCH HÀNG', style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF717784), fontWeight: FontWeight.w600)),
                                  Text(
                                    currentOrder.customerName.isEmpty ? 'Khách lẻ' : currentOrder.customerName,
                                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (currentOrder.customerPhone.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF717784)),
                              const SizedBox(width: 12),
                              Text(currentOrder.customerPhone, style: GoogleFonts.inter(fontSize: 14)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  
                  // Item List Card
                  _buildDesignCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.shopping_bag, color: Color(0xFF0058A7), size: 20),
                            const SizedBox(width: 8),
                            Text('Danh sách hàng hóa', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(4)),
                              child: Text('${currentOrder.items.length} món', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ...currentOrder.items.map((item) {
                          final product = _productCache[item.productId];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF0F2F5),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: product != null && product.imagePaths.isNotEmpty
                                      ? ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.file(
                                            File(product.imagePaths.first),
                                            fit: BoxFit.cover,
                                            errorBuilder: (context, error, stackTrace) {
                                              return const Icon(Icons.fastfood, color: Color(0xFF0058A7), size: 24);
                                            },
                                          ),
                                        )
                                      : const Icon(Icons.fastfood, color: Color(0xFF0058A7), size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.productName, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                                      Text('Đơn giá: ${_formatCurrency(item.unitPrice)}/${item.unit ?? ''}', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF717784))),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text('x${item.quantity} ${item.unit ?? ''}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                                          const Spacer(),
                                          Text(_formatCurrency(item.subtotal), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  
                  // Payment Detail Card
                  _buildDesignCard(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.payments, color: Color(0xFF0058A7), size: 20),
                            const SizedBox(width: 8),
                            Text('Chi tiết thanh toán', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const Divider(height: 24),
                        _buildSummaryRowDesign('Tổng tiền hàng', _formatCurrency(currentOrder.totalAmount + currentOrder.discount)),
                        _buildSummaryRowDesign('Giảm giá', 
                          currentOrder.discount > 0 
                            ? currentOrder.discountType == 'percent'
                                  ? '- ${currentOrder.discountValue}% (${_formatCurrency(currentOrder.discount)})'
                                  : '- ${_formatCurrency(currentOrder.discountValue)}'
                            : '0đ'
                          , valueColor: currentOrder.discount > 0 ? Colors.red : null),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Khách phải trả', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                            Text(_formatCurrency(currentOrder.totalAmount), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0058A7))),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Khách đã trả', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF2E7D32))),
                              Text(_formatCurrency(currentOrder.paidAmount), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF2E7D32))),
                            ],
                          ),
                        ),
                        if (currentOrder.remainingAmount > 0) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            decoration: BoxDecoration(color: const Color(0xFFFDE8E8), borderRadius: BorderRadius.circular(8)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Còn nợ', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFFE02424))),
                                Text(_formatCurrency(currentOrder.remainingAmount), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFFE02424))),
                              ],
                            ),
                          ),
                        ],
                        
                        // Payment History (Debt Collections)
                        if (currentOrder.paymentHistory.isNotEmpty) ...[
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.history, size: 16, color: Color(0xFF64748B)),
                              const SizedBox(width: 8),
                              Text('Lịch sử thu nợ', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: const Color(0xFF64748B))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ...currentOrder.paymentHistory.map((record) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(DateFormat('dd/MM/yyyy HH:mm').format(record.date), style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
                                    Text(record.method, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8))),
                                  ],
                                ),
                                Text('+${_formatCurrency(record.amount)}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF2E7D32))),
                              ],
                            ),
                          )),
                        ],
                      ],
                    ),
                  ),
                  
                  // Notes Card
                  if (currentOrder.note != null && currentOrder.note!.isNotEmpty)
                    _buildDesignCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.info, color: Color(0xFF717784), size: 18),
                              const SizedBox(width: 8),
                              Text('GHI CHÚ', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w700, color: const Color(0xFF717784))),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '"${currentOrder.note}"',
                            style: GoogleFonts.inter(fontSize: 13, fontStyle: FontStyle.italic, color: const Color(0xFF4B5563)),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Bottom Actions (Hide if fully collected)
          if (currentOrder.paymentStatus != 'paid' && currentOrder.paymentStatus != 'fully_collected')
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DebtPaymentScreen(order: currentOrder),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0058A7),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 52),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.add_card, size: 20),
                        const SizedBox(width: 10),
                        Text('Tạo thu nợ', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ),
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
    IconData icon;

    switch (status) {
      case 'paid':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        label = 'Hoàn thành';
        icon = Icons.check_circle;
        break;
      case 'fully_collected':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        label = 'Đã thu đủ';
        icon = Icons.assignment_turned_in_rounded; // Distinct icon
        break;
      case 'partial':
        bg = const Color(0xFFE3F2FD);
        text = const Color(0xFF0D47A1);
        label = 'Tạm ứng';
        icon = Icons.payment;
        break;
      default:
        bg = const Color(0xFFFEF3E7);
        text = const Color(0xFFE65100);
        label = 'Nợ';
        icon = Icons.access_time_filled;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: text),
          const SizedBox(width: 4),
          Text(label, style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: text)),
        ],
      ),
    );
  }

  Widget _buildDesignCard({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: child,
    );
  }

  Widget _buildSummaryRowDesign(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF717784))),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: valueColor ?? const Color(0xFF0B1C30),
            ),
          ),
        ],
      ),
    );
  }
}
