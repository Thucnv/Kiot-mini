import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/inventory/create_import_receipt_screen.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/presentation/printer/receipt_preview_screen.dart';

class ImportReceiptDetailScreen extends ConsumerStatefulWidget {
  final ImportReceipt receipt;
  final int shopId;

  const ImportReceiptDetailScreen({required this.receipt, required this.shopId, super.key});

  @override
  ConsumerState<ImportReceiptDetailScreen> createState() => _ImportReceiptDetailScreenState();
}

class _ImportReceiptDetailScreenState extends ConsumerState<ImportReceiptDetailScreen> {
  final bool _isLoading = false;
  final Map<int, TextEditingController> _quantityControllers = {};
  final Map<int, TextEditingController> _priceControllers = {};

  @override
  void initState() {
    super.initState();
    for (final item in widget.receipt.items) {
      _quantityControllers[item.id] = TextEditingController(text: item.quantity.toString());
      _priceControllers[item.id] = TextEditingController(text: item.costPrice.toString());
    }
  }

  @override
  void dispose() {
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String _formatCurrency(int amount) {
      return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0)
          .format(amount).trim();
    }

    final RegExp discountRegex = RegExp(r'\[Giảm giá: -(\d+)đ \(([^)]+)\)\]');
    final match = discountRegex.firstMatch(widget.receipt.note ?? '');
    int discountAmount = 0;
    String discountDesc = '';
    String displayNote = widget.receipt.note ?? '';

    if (match != null) {
      discountAmount = int.tryParse(match.group(1) ?? '0') ?? 0;
      discountDesc = match.group(2) ?? '';
      displayNote = displayNote.replaceAll(match.group(0)!, '').trim();
    }

    // Parse cancellation logs
    final RegExp cancelRegex = RegExp(r'\[Hủy một phần - ([^\]]+)\]:\s*(.*)');
    final List<Map<String, String>> cancelLogs = [];
    final List<String> remainingNotes = [];
    
    for (final line in displayNote.split('\n')) {
      final m = cancelRegex.firstMatch(line);
      if (m != null) {
        cancelLogs.add({
          'time': m.group(1) ?? '',
          'reason': m.group(2) ?? '',
        });
      } else if (line.trim().isNotEmpty) {
        remainingNotes.add(line);
      }
    }
    
    final hasCancel = widget.receipt.items.any((item) => item.quantity < item.originalQuantity);
    final isFullyCancelled = widget.receipt.items.isNotEmpty && widget.receipt.items.every((item) => item.quantity == 0);

    Widget _buildHeaderBadges() {
      if (widget.receipt.status == 'cancelled' || isFullyCancelled) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFEE2E2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cancel_outlined, size: 12, color: Color(0xFFBA1A1A)),
              const SizedBox(width: 4),
              Text(
                'ĐÃ HỦY TOÀN BỘ',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFBA1A1A),
                ),
              ),
            ],
          ),
        );
      } else if (hasCancel) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEDD5),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_amber_rounded, size: 12, color: Color(0xFFEA580C)),
              const SizedBox(width: 4),
              Text(
                'CÓ HỦY MỘT PHẦN',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFFEA580C),
                ),
              ),
            ],
          ),
        );
      } else {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFDCFCE7),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check_circle_outline, size: 12, color: Color(0xFF16A34A)),
              const SizedBox(width: 4),
              Text(
                'ĐÃ NHẬP HÀNG',
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF16A34A),
                ),
              ),
            ],
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: const IconThemeData(color: Color(0xFF0058A7)),
        title: Text(
          'CHI TIẾT PHIẾU NHẬP',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF0058A7),
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Color(0xFF0058A7)),
            onPressed: () => _printReceipt(widget.receipt),
            tooltip: 'In phiếu',
          )
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Receipt Info Card
                    Container(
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
                                widget.receipt.receiptCode,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0058A7),
                                ),
                              ),
                              _buildHeaderBadges(),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 6),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm').format(widget.receipt.receiptDate),
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Text('|', style: TextStyle(color: Color(0xFFCBD5E1))),
                              const SizedBox(width: 8),
                              const Icon(Icons.person_outline, size: 14, color: Color(0xFF64748B)),
                              const SizedBox(width: 6),
                              Text(
                                'Admin',
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF64748B),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),
                          _buildInfoRow('Nhà cung cấp', widget.receipt.supplier ?? 'Không có'),
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'TỔNG TIỀN THỰC TẾ',
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF64748B),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Text(
                                '${_formatCurrency(widget.receipt.totalAmount)}đ',
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0058A7),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Items List Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Danh sách hàng nhập',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0B1C30),
                          ),
                        ),
                        Text(
                          '${widget.receipt.items.length} mặt hàng',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...widget.receipt.items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      return _buildItemCard(item, index);
                    }),

                    // Total Calculation Card
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Tổng tiền hàng',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                              Text(
                                '${_formatCurrency(widget.receipt.totalAmount + discountAmount)}đ',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF0B1C30),
                                ),
                              ),
                            ],
                          ),
                          if (discountAmount > 0) ...[
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Giảm giá ($discountDesc)',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    color: const Color(0xFFE11D48),
                                  ),
                                ),
                                Text(
                                  '-${_formatCurrency(discountAmount)}đ',
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFFE11D48),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const Divider(height: 24, thickness: 1, color: Color(0xFFF1F5F9)),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Cần thanh toán',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0B1C30),
                                ),
                              ),
                              Text(
                                '${_formatCurrency(widget.receipt.totalAmount)}đ',
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF0058A7),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Ghi chú Section (moved below)
                    if (remainingNotes.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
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
                              children: [
                                const Icon(Icons.sticky_note_2_outlined, size: 16, color: Color(0xFF0058A7)),
                                const SizedBox(width: 8),
                                Text(
                                  'Ghi chú phiếu nhập'.toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: const Color(0xFF0B1C30),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              remainingNotes.join('\n'),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF334155),
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    // Cancellation Logs Section
                    if (cancelLogs.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFFFEDD5)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, size: 16, color: Color(0xFFEA580C)),
                                const SizedBox(width: 8),
                                Text(
                                  'Lịch sử hủy một phần'.toUpperCase(),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: const Color(0xFFEA580C),
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            ...cancelLogs.map((log) => Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(color: Color(0xFFEA580C), fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: RichText(
                                      text: TextSpan(
                                        style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF431407), height: 1.4),
                                        children: [
                                          TextSpan(
                                            text: '[${log['time']}]: ',
                                            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFFC2410C)),
                                          ),
                                          TextSpan(
                                            text: log['reason'] ?? '',
                                            style: const TextStyle(fontStyle: FontStyle.italic),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )).map((e) => e),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, -4),
              ),
            ],
            border: const Border(
              top: BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _printReceipt(widget.receipt),
                  icon: const Icon(Icons.print, size: 18),
                  label: const Text('In phiếu'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0058A7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              if (widget.receipt.status == 'completed' || widget.receipt.status == 'partial_cancelled') ...[
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PartialCancelReceiptScreen(
                            receipt: widget.receipt,
                            shopId: widget.shopId,
                          ),
                        ),
                      ).then((value) {
                        if (value == true && context.mounted) {
                          Navigator.pop(context, true);
                        }
                      });
                    },
                    icon: const Icon(Icons.remove_circle_outline, size: 18),
                    label: const Text('Hủy'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFBA1A1A),
                      side: const BorderSide(color: Color(0xFFBA1A1A), width: 1.5),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  void _printReceipt(ImportReceipt receipt) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bản in thử nghiệm',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'HÓA ĐƠN NHẬP HÀNG',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          'Mã phiếu: ${receipt.receiptCode}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.receiptDate)}', style: GoogleFonts.inter(fontSize: 12)),
                      Text('Nhà cung cấp: ${receipt.supplier ?? "N/A"}', style: GoogleFonts.inter(fontSize: 12)),
                      const Divider(color: Colors.black26),
                      ...receipt.items.map((item) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.itemName} x${item.quantity}',
                                  style: GoogleFonts.inter(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0).format(item.subtotal).trim()} đ',
                                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(color: Colors.black26),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Tổng tiền:', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold)),
                          Text(
                            '${NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0).format(receipt.totalAmount).trim()} đ',
                            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('In phiếu'),
                        onPressed: () async {
                          Navigator.pop(context);
                          final shop = ref.read(authNotifierProvider).currentShop;
                          if (shop == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Không tìm thấy thông tin cửa hàng để in'),
                                backgroundColor: Color(0xFFDC2626),
                              ),
                            );
                            return;
                          }
                          
                          final receiptToPrint = Receipt(
                            storeName: shop.name,
                            address: shop.address,
                            phone: shop.phone,
                            receiptNumber: receipt.receiptCode,
                            dateTime: receipt.receiptDate,
                            customerName: receipt.supplier ?? 'Không xác định',
                            customerPhone: null,
                            items: receipt.items
                                .map((item) => ReceiptItem(
                                      productName: item.itemName ?? 'Sản phẩm',
                                      quantity: item.quantity,
                                      unitPrice: item.costPrice,
                                      total: item.subtotal,
                                      unit: item.unit.isNotEmpty ? item.unit : null,
                                    ))
                                .toList(),
                            discount: 0,
                            total: receipt.totalAmount,
                            paidAmount: receipt.totalAmount,
                            remainingDebt: 0,
                            footerMessage: 'Cảm ơn quý khách. Hẹn gặp lại!',
                            note: receipt.note,
                            title: 'HÓA ĐƠN NHẬP HÀNG',
                            customerLabel: 'Nhà cung cấp',
                          );

                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReceiptPreviewScreen(
                                receipt: receiptToPrint,
                                confirmLabel: 'In phiếu',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0058A7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _duplicateReceipt(ImportReceipt receipt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CreateImportReceiptScreen(
          shopId: widget.shopId,
          duplicateReceipt: receipt,
        ),
      ),
    ).then((_) {
      ref.read(posNotifierProvider.notifier).loadProducts();
    });
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: const Color(0xFF64748B),
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF0B1C30),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;
    String label;

    switch (status) {
      case 'completed':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        label = 'Hoàn thành';
        break;
      case 'partial_cancelled':
        bg = const Color(0xFFE3F2FD);
        text = const Color(0xFF0D47A1);
        label = 'Hủy một phần';
        break;
      case 'cancelled':
        bg = const Color(0xFFFEF3E7);
        text = const Color(0xFFE65100);
        label = 'Đã hủy';
        break;
      default:
        bg = const Color(0xFFF1F5F9);
        text = const Color(0xFF64748B);
        label = status;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: text,
        ),
      ),
    );
  }

  Widget _buildCancelProgressBar(int remainingQty, int cancelledQty) {
    final total = remainingQty + cancelledQty;
    if (total == 0) return const SizedBox.shrink();
    final remainingPercent = remainingQty / total;
    final cancelledPercent = cancelledQty / total;

    return Container(
      height: 6,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        color: const Color(0xFFF1F5F9),
      ),
      child: Row(
        children: [
          if (remainingQty > 0)
            Expanded(
              flex: (remainingPercent * 100).round(),
              child: Container(
                decoration: const BoxDecoration(
                  color: Color(0xFF16A34A),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(3),
                    bottomLeft: Radius.circular(3),
                  ),
                ),
              ),
            ),
          if (cancelledQty > 0)
            Expanded(
              flex: (cancelledPercent * 100).round(),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  borderRadius: BorderRadius.only(
                    topRight: const Radius.circular(3),
                    bottomRight: const Radius.circular(3),
                    topLeft: remainingQty == 0 ? const Radius.circular(3) : Radius.zero,
                    bottomLeft: remainingQty == 0 ? const Radius.circular(3) : Radius.zero,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildItemCard(ImportReceiptItem item, int index) {
    String _formatCurrency(int amount) {
      return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0)
          .format(amount).trim();
    }

    final isFullyCancelled = item.quantity == 0;
    final isPartiallyCancelled = item.quantity < item.originalQuantity && item.quantity > 0;
    final cancelledQty = item.originalQuantity - item.quantity;

    Widget badge;
    if (isFullyCancelled) {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel, size: 10, color: Color(0xFFBA1A1A)),
            const SizedBox(width: 4),
            Text(
              'ĐÃ HỦY TOÀN BỘ',
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFBA1A1A),
              ),
            ),
          ],
        ),
      );
    } else if (isPartiallyCancelled) {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEDD5),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning, size: 10, color: Color(0xFFEA580C)),
            const SizedBox(width: 4),
            Text(
              'HỦY MỘT PHẦN',
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFEA580C),
              ),
            ),
          ],
        ),
      );
    } else {
      badge = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, size: 10, color: Color(0xFF16A34A)),
            const SizedBox(width: 4),
            Text(
              'Bình thường',
              style: GoogleFonts.inter(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF16A34A),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isFullyCancelled ? const Color(0xFFF1F5F9) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.itemType == 'material' ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.itemType == 'material' ? 'NL' : 'HH',
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: item.itemType == 'material' ? const Color(0xFF3B82F6) : const Color(0xFF16A34A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            item.itemName ?? 'Unknown',
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: isFullyCancelled ? const Color(0xFF94A3B8) : const Color(0xFF0F172A),
                              decoration: isFullyCancelled ? TextDecoration.lineThrough : null,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Mã: ${item.itemSku ?? ''}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              badge,
            ],
          ),
          if (isPartiallyCancelled) ...[
            const SizedBox(height: 12),
            _buildCancelProgressBar(item.quantity, cancelledQty),
          ],
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SL ban đầu',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.originalQuantity} ${item.unit}',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                      decoration: isFullyCancelled ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ],
              ),
              if (cancelledQty > 0)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SL hủy',
                      style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFEF4444)),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$cancelledQty ${item.unit}',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Đơn giá',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_formatCurrency(item.costPrice)}đ',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Thành tiền',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF94A3B8)),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isFullyCancelled ? '0đ' : '${_formatCurrency(item.subtotal)}đ',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isFullyCancelled ? const Color(0xFF94A3B8) : const Color(0xFF0058A7),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (!isFullyCancelled && (widget.receipt.status == 'completed' || widget.receipt.status == 'partial_cancelled')) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  final navigatorContext = context;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PartialCancelReceiptScreen(
                        receipt: widget.receipt,
                        shopId: widget.shopId,
                      ),
                    ),
                  ).then((value) {
                    if (value == true && navigatorContext.mounted) {
                      Navigator.pop(navigatorContext, true);
                    }
                  });
                },
                icon: const Icon(Icons.remove_circle_outline, size: 16),
                label: const Text('HỦY MỘT PHẦN'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFEA580C),
                  side: const BorderSide(color: Color(0xFFEA580C)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  textStyle: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: const Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF0B1C30),
          ),
        ),
      ],
    );
  }
}

// ==========================================
// PARTIAL CANCEL RECEIPT SCREEN
// ==========================================
class PartialCancelReceiptScreen extends ConsumerStatefulWidget {
  final ImportReceipt receipt;
  final int shopId;

  const PartialCancelReceiptScreen({
    required this.receipt,
    required this.shopId,
    super.key,
  });

  @override
  ConsumerState<PartialCancelReceiptScreen> createState() => _PartialCancelReceiptScreenState();
}

class _PartialCancelReceiptScreenState extends ConsumerState<PartialCancelReceiptScreen> {
  final List<ImportReceiptItem> _selectedItems = [];
  final Map<int, int> _cancelQuantities = {};
  final TextEditingController _reasonController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Default all cancel quantities to 0
    for (final item in widget.receipt.items) {
      _cancelQuantities[item.id] = 0;
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _printReceipt(ImportReceipt receipt) {
    // Reuse original print dialog mockup for premium feel
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Bản in thử nghiệm',
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          'HÓA ĐƠN HỦY NHẬP HÀNG',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFBA1A1A),
                          ),
                        ),
                      ),
                      Center(
                        child: Text(
                          'Mã phiếu gốc: ${receipt.receiptCode}',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text('Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(DateTime.now())}', style: GoogleFonts.inter(fontSize: 12)),
                      Text('Lý do hủy: ${_reasonController.text.isNotEmpty ? _reasonController.text : "Không có"}', style: GoogleFonts.inter(fontSize: 12)),
                      const Divider(color: Colors.black26),
                      ..._selectedItems.map((item) {
                        final qty = _cancelQuantities[item.id] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.itemName} x$qty',
                                  style: GoogleFonts.inter(fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '-${NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0).format(qty * item.costPrice).trim()} đ',
                                style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.bold, color: const Color(0xFFBA1A1A)),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('Hủy'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.print, size: 18),
                        label: const Text('In phiếu hủy'),
                        onPressed: () async {
                          Navigator.pop(context);
                          final shop = ref.read(authNotifierProvider).currentShop;
                          if (shop == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Không tìm thấy thông tin cửa hàng để in'),
                                backgroundColor: Color(0xFFDC2626),
                              ),
                            );
                            return;
                          }
                          
                          // Build Receipt from cancelled items
                          final receiptToPrint = Receipt(
                            storeName: shop.name,
                            address: shop.address,
                            phone: shop.phone,
                            receiptNumber: receipt.receiptCode,
                            dateTime: DateTime.now(),
                            customerName: receipt.supplier ?? 'Không xác định',
                            customerPhone: null,
                            items: _selectedItems.map((item) {
                              final qty = _cancelQuantities[item.id] ?? 0;
                              return ReceiptItem(
                                productName: item.itemName ?? 'Sản phẩm',
                                quantity: qty,
                                unitPrice: item.costPrice,
                                total: qty * item.costPrice,
                                unit: item.unit.isNotEmpty ? item.unit : null,
                              );
                            }).toList(),
                            discount: 0,
                            total: _selectedItems.fold<int>(0, (sum, item) {
                              final qty = _cancelQuantities[item.id] ?? 0;
                              return sum + (qty * item.costPrice);
                            }),
                            paidAmount: 0,
                            remainingDebt: 0,
                            footerMessage: 'Lý do hủy: ${_reasonController.text.isNotEmpty ? _reasonController.text : "Không có"}',
                            note: 'Hóa đơn hủy của phiếu: ${receipt.receiptCode}',
                            title: 'HÓA ĐƠN HỦY NHẬP HÀNG',
                            customerLabel: 'Nhà cung cấp',
                          );

                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ReceiptPreviewScreen(
                                receipt: receiptToPrint,
                                confirmLabel: 'In phiếu hủy',
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFBA1A1A),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _submitCancellation() async {
    if (_selectedItems.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chọn ít nhất một mặt hàng để hủy'),
          backgroundColor: Color(0xFFBA1A1A),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Structure the cancellation items lists with the quantities to be cancelled
      final List<ImportReceiptItem> itemsToCancel = [];
      for (final item in _selectedItems) {
        final cancelQty = _cancelQuantities[item.id] ?? 0;
        if (cancelQty > 0) {
          itemsToCancel.add(item.copyWith(quantity: cancelQty));
        }
      }

      if (itemsToCancel.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Số lượng hủy của các mặt hàng đã chọn phải lớn hơn 0'),
            backgroundColor: Color(0xFFBA1A1A),
          ),
        );
        setState(() => _isLoading = false);
        return;
      }

      final result = await ref.read(importReceiptRepositoryProvider).partiallyCancelImportReceipt(
        widget.receipt.id,
        itemsToCancel,
        _reasonController.text,
      );

      if (mounted) {
        result.fold(
          (failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message), backgroundColor: const Color(0xFFBA1A1A)),
            );
          },
          (success) {
            ref.read(authNotifierProvider.notifier).triggerAutoBackup();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Hủy một phần phiếu nhập hàng thành công'),
                backgroundColor: Color(0xFF1E7E34),
              ),
            );
            Navigator.pop(context, true); // Return true so detail screen also refreshes
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: const Color(0xFFBA1A1A)),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Hủy một phần nhập hàng',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.print, color: Color(0xFF0058A7)),
            onPressed: () => _printReceipt(widget.receipt),
          ),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Receipt Summary Card
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFE0F2FE),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long,
                                    color: Color(0xFF0058A7),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            widget.receipt.receiptCode,
                                            style: GoogleFonts.inter(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w700,
                                              color: const Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE6F4EA),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              'ĐÃ NHẬP HÀNG',
                                              style: GoogleFonts.inter(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E7E34),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Ngày nhập: ${DateFormat('dd/MM/yyyy HH:mm').format(widget.receipt.receiptDate)}',
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: const Color(0xFF64748B),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          // List section header
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Danh sách mặt hàng',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                              Text(
                                'Chọn mặt hàng để hủy',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: const Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          // Items list builder
                          ...widget.receipt.items.map((item) {
                            final isChecked = _selectedItems.contains(item);
                            final cancelQty = _cancelQuantities[item.id] ?? 0;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isChecked ? const Color(0xFF0058A7) : const Color(0xFFE2E8F0),
                                  width: isChecked ? 1.5 : 1.0,
                                ),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Beautiful Custom Checkbox
                                  Checkbox(
                                    activeColor: const Color(0xFF0058A7),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    value: isChecked,
                                    onChanged: (val) {
                                      setState(() {
                                        if (val == true) {
                                          _selectedItems.add(item);
                                          _cancelQuantities[item.id] = item.quantity;
                                        } else {
                                          _selectedItems.remove(item);
                                          _cancelQuantities[item.id] = 0;
                                        }
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                              decoration: BoxDecoration(
                                                color: item.itemType == 'material' ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                item.itemType == 'material' ? 'NL' : 'HH',
                                                style: GoogleFonts.inter(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.w800,
                                                  color: item.itemType == 'material' ? const Color(0xFF3B82F6) : const Color(0xFF16A34A),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            Expanded(
                                              child: Text(
                                                item.itemName ?? 'Unknown',
                                                style: GoogleFonts.inter(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(0xFF0F172A),
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Mã SP: ${item.itemSku ?? ''}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: const Color(0xFF64748B),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          'ĐÃ NHẬP ${item.quantity} ${item.unit}',
                                          style: GoogleFonts.inter(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF16A34A),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        // Cancel quantity selector section
                                        Text(
                                          'SỐ LƯỢNG HỦY',
                                          style: GoogleFonts.inter(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF94A3B8),
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            // Decrease quantity button
                                            InkWell(
                                              onTap: () {
                                                if (cancelQty > 0) {
                                                  setState(() {
                                                    _cancelQuantities[item.id] = cancelQty - 1;
                                                    if (_cancelQuantities[item.id] == 0) {
                                                      _selectedItems.remove(item);
                                                    } else if (!isChecked) {
                                                      _selectedItems.add(item);
                                                    }
                                                  });
                                                }
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: const Color(0xFFCBD5E1)),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Icon(
                                                  Icons.remove,
                                                  size: 16,
                                                  color: Color(0xFF64748B),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              '$cancelQty',
                                              style: GoogleFonts.inter(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF0F172A),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            // Increase quantity button
                                            InkWell(
                                              onTap: () {
                                                if (cancelQty < item.quantity) {
                                                  setState(() {
                                                    _cancelQuantities[item.id] = cancelQty + 1;
                                                    if (!isChecked) {
                                                      _selectedItems.add(item);
                                                    }
                                                  });
                                                }
                                              },
                                              child: Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  border: Border.all(color: const Color(0xFFCBD5E1)),
                                                  borderRadius: BorderRadius.circular(6),
                                                ),
                                                child: const Icon(
                                                  Icons.add,
                                                  size: 16,
                                                  color: Color(0xFF0058A7),
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            // Red Trash button on right
                                            IconButton(
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                color: Color(0xFFBA1A1A),
                                              ),
                                              onPressed: () {
                                                setState(() {
                                                  _selectedItems.remove(item);
                                                  _cancelQuantities[item.id] = 0;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).map((e) => e),
                          const SizedBox(height: 24),
                          // Reason Section
                          Row(
                            children: [
                              const Icon(Icons.edit_note, color: Color(0xFF0058A7)),
                              const SizedBox(width: 8),
                              Text(
                                'Lý do hủy',
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: TextField(
                              controller: _reasonController,
                              maxLines: 3,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                hintText: 'Nhập lý do hủy phiếu nhập này (ví dụ: Hàng lỗi, nhập nhầm số lượng, trả hàng nhà cung cấp...)',
                                hintStyle: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: const Color(0xFF94A3B8),
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.all(16),
                              ),
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Sticky bottom bar
                  SafeArea(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        border: Border(
                          top: BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('Quay lại'),
                              onPressed: () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFBA1A1A),
                                backgroundColor: Colors.white,
                                side: const BorderSide(color: Color(0xFFBA1A1A)),
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.check_circle_outline, size: 18),
                              label: const Text('Xác nhận hủy'),
                              onPressed: _submitCancellation,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFBA1A1A),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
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
}
