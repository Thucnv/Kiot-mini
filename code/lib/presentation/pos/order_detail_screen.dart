import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/presentation/pos/pos_notifier.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/presentation/pos/pos_state.dart';
import 'package:kiotpro_pos/presentation/pos/receipt_print_screen.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';

class OrderDetailScreen extends ConsumerStatefulWidget {
  final POSState state;
  final POSNotifier notifier;

  const OrderDetailScreen({
    super.key,
    required this.state,
    required this.notifier,
  });

  @override
  ConsumerState<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends ConsumerState<OrderDetailScreen> {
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
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: 'đ', decimalDigits: 0).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final notifier = widget.notifier;

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]);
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
          'Chi tiết đơn hàng',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0058A7)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Color(0xFF0058A7)),
            onPressed: () {
              // Just preview the receipt without finalizing the order or clearing the cart
              final previewOrder = Order(
                id: 0,
                shopId: 0,
                customerName: state.customerName.isEmpty ? 'Khách lẻ' : state.customerName,
                customerPhone: state.customerPhone,
                note: state.note.isEmpty ? null : state.note,
                totalAmount: notifier.totalAmount,
                discount: notifier.discountAmount,
                discountType: state.discountType,
                discountValue: state.discount,
                paymentStatus: state.paymentStatus,
                paidAmount: state.paidAmount,
                remainingAmount: notifier.finalAmount - state.paidAmount,
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
                items: state.cartItems.map((item) => OrderItem(
                  id: 0,
                  orderId: 0,
                  productId: item.product.id,
                  productName: item.product.name,
                  productSku: item.product.sku,
                  quantity: item.quantity,
                  unitPrice: item.product.price,
                  subtotal: item.subtotal,
                  unit: item.product.unit,
                  createdAt: DateTime.now(),
                )).toList(),
              );

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReceiptPrintScreen(
                    order: previewOrder,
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
                            Text('Đơn hàng mới', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                            const Icon(Icons.copy, size: 16, color: Color(0xFF717784)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today, size: 14, color: Color(0xFF717784)),
                            const SizedBox(width: 6),
                            Text(
                              DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now()),
                              style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF717784)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFFFF3E0), borderRadius: BorderRadius.circular(20)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.access_time_filled, size: 14, color: Color(0xFFE65100)),
                              const SizedBox(width: 4),
                              Text('Đang xác nhận', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFFE65100))),
                            ],
                          ),
                        ),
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
                                    state.customerName.isEmpty ? 'Khách lẻ' : state.customerName,
                                    style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (state.customerPhone.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.phone_outlined, size: 18, color: Color(0xFF717784)),
                              const SizedBox(width: 12),
                              Text(state.customerPhone, style: GoogleFonts.inter(fontSize: 14)),
                            ],
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF717784)),
                            const SizedBox(width: 12),
                            Text('Tại quầy', style: GoogleFonts.inter(fontSize: 14)),
                          ],
                        ),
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
                            Text('Danh sách món hàng', style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(4)),
                              child: Text('${state.cartItems.length} món', style: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        ...state.cartItems.map((item) => Padding(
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
                                child: item.product.imagePaths.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          File(item.product.imagePaths.first),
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
                                    Text(item.product.name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600)),
                                    Text('Đơn giá: ${_formatCurrency(item.product.price)}/${item.product.unit ?? ''}', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF717784))),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Text('x${item.quantity} ${item.product.unit ?? ''}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500)),
                                        const Spacer(),
                                        Text(_formatCurrency(item.subtotal), style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )),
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
                        _buildSummaryRowDesign('Tổng tiền hàng', _formatCurrency(notifier.totalAmount)),
                        _buildSummaryRowDesign(
                          'Giảm giá',
                          notifier.discountAmount > 0
                              ? state.discountType == 'percent'
                                  ? '- ${state.discount}% (${_formatCurrency(notifier.discountAmount)})'
                                  : '- ${_formatCurrency(notifier.discountAmount)}'
                              : '0đ',
                          valueColor: notifier.discountAmount > 0 ? Colors.red : null,
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Khách cần trả', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                            Text(_formatCurrency(notifier.finalAmount), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0058A7))),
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
                              Text(_formatCurrency(state.paidAmount), style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800, color: const Color(0xFF2E7D32))),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Notes Card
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
                          state.note.isEmpty ? '"Không có ghi chú."' : '"${state.note}"',
                          style: GoogleFonts.inter(fontSize: 13, fontStyle: FontStyle.italic, color: const Color(0xFF4B5563)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE0E0E0))),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () async {
                        final result = await notifier.processOrder();
                        result.fold(
                          (failure) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
                            );
                          },
                          (order) {
                            notifier.clearCart();
                            notifier.loadProducts(); // Refresh stock after deduction
                            ref.read(orderHistoryNotifierProvider.notifier).loadOrders();
                            ref.read(authNotifierProvider.notifier).triggerAutoBackup();
                            Navigator.pop(context); // Go back to POS
                          },
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        backgroundColor: const Color(0xFF0058A7),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: BorderSide.none,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 18),
                          const SizedBox(width: 8),
                          Text('Đồng ý', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: const BorderSide(color: Color(0xFFBA1A1A)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.cancel, size: 18, color: Color(0xFFBA1A1A)),
                          const SizedBox(width: 8),
                          Text('Thoát', style: GoogleFonts.inter(color: const Color(0xFFBA1A1A), fontSize: 15, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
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
