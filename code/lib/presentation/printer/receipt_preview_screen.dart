import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/printer/print_receipt_flow.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_screen.dart';

/// Text-based preview that mirrors the ESC/POS layout produced by
/// [ReceiptBuilder]. Used both as a confirmation before printing
/// and as a fallback if no printer is configured.
class ReceiptPreviewScreen extends ConsumerWidget {
  const ReceiptPreviewScreen({
    super.key,
    required this.receipt,
    this.confirmLabel,
    this.useCallerPrinter = false,
  });

  final Receipt receipt;

  /// When `true`, the bottom "In hóa đơn" button simply pops the screen
  /// with `true` so the caller can run its own printing logic. When
  /// `false` (default) the screen calls [PrintReceiptFlow.run] itself.
  final bool useCallerPrinter;

  /// Optional override for the confirm-button label.
  final String? confirmLabel;

  static const _primary = Color(0xFF0070D2);
  static const _neutral = Color(0xFF475569);
  static const _danger = Color(0xFFDC2626);

  String _money(int amount) =>
      NumberFormat.decimalPattern('vi_VN').format(amount);

  int get _subtotal => receipt.items.fold<int>(0, (s, i) => s + i.total);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(authNotifierProvider).currentShop;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF0058A7)),
        title: Text('Xem trước hóa đơn',
            style: GoogleFonts.inter(
                color: const Color(0xFF0058A7),
                fontWeight: FontWeight.w700,
                fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            tooltip: 'Cấu hình máy in',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const PrinterSettingsScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    width: 320,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: DefaultTextStyle(
                      style: GoogleFonts.robotoMono(
                          fontSize: 13, color: const Color(0xFF1E293B)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _previewLines(),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context, false),
                      icon: const Icon(Icons.close),
                      label: Text(useCallerPrinter ? 'Hủy' : 'Đóng'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _neutral,
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: useCallerPrinter
                          ? () => Navigator.pop(context, true)
                          : (shop == null
                              ? null
                              : () => _print(context, ref, shop.id)),
                      icon: const Icon(Icons.print),
                      label: Text(confirmLabel ?? 'In hóa đơn'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _previewLines() {
    final lines = <Widget>[];
    lines.add(_center(receipt.storeName,
        style: GoogleFonts.robotoMono(
            fontSize: 16, fontWeight: FontWeight.w700)));
    if ((receipt.address ?? '').isNotEmpty) lines.add(_center(receipt.address!));
    if ((receipt.phone ?? '').isNotEmpty) lines.add(_center('DT: ${receipt.phone!}'));
    lines.add(const _Divider());
    final receiptTitle = receipt.title ?? 'Hóa đơn';
    lines.add(Text('$receiptTitle: ${receipt.receiptNumber}',
        style: const TextStyle(fontWeight: FontWeight.w700)));
    lines.add(Text(
        'Ngày: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.dateTime)}'));
    if ((receipt.customerName ?? '').isNotEmpty) {
      final customerLabel = receipt.customerLabel ?? 'Khách';
      lines.add(Text('$customerLabel: ${receipt.customerName!}'));
    }
    if ((receipt.customerPhone ?? '').isNotEmpty) {
      lines.add(Text('SĐT: ${receipt.customerPhone!}'));
    }
    lines.add(const _Divider());
    for (final item in receipt.items) {
      lines.add(Text(item.unit != null && item.unit!.isNotEmpty ? '${item.productName} (${item.unit})' : item.productName,
          style: const TextStyle(fontWeight: FontWeight.w600)));
      lines.add(Row(
        children: [
          Expanded(child: Text('${item.quantity} x ${_money(item.unitPrice)}')),
          Text(_money(item.total)),
        ],
      ));
    }
    lines.add(const _Divider());
    final totalQuantity = receipt.items.fold<int>(0, (s, i) => s + i.quantity);
    lines.add(_kv('Tổng số lượng', totalQuantity.toString(), bold: true));
    lines.add(_kv('Tổng tiền', _money(_subtotal), bold: true));
    if (receipt.discount > 0) {
      lines.add(_kv('Giảm giá', '-${_money(receipt.discount)}', bold: true));
    }
    lines.add(_kv('Thanh toán', _money(receipt.paidAmount), bold: true));
    if (receipt.remainingDebt > 0) {
      lines.add(_kv('Còn nợ', _money(receipt.remainingDebt),
          bold: true, color: _danger));
    }
    lines.add(const _Divider());
    if ((receipt.note ?? '').isNotEmpty) {
      lines.add(Text('Ghi chú: ${receipt.note!}', style: const TextStyle(fontWeight: FontWeight.w600)));
      lines.add(const _Divider());
    }
    lines.add(_center(receipt.footerMessage,
        style: const TextStyle(fontWeight: FontWeight.w600)));
    return lines;
  }

  Widget _center(String text, {TextStyle? style}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Text(text, textAlign: TextAlign.center, style: style?.copyWith(inherit: false)),
      );

  Widget _kv(String left, String right, {bool bold = false, Color? color}) {
    final style = TextStyle(
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400, color: color);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(
        children: [
          Expanded(child: Text(left, style: style)),
          Text(right, style: style),
        ],
      ),
    );
  }

  Future<void> _print(BuildContext context, WidgetRef ref, int shopId) async {
    await PrintReceiptFlow.run(
      context: context,
      ref: ref,
      shopId: shopId,
      receipt: receipt,
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 4),
        child: Text('--------------------------------',
            textAlign: TextAlign.center),
      );
}
