import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/di/printer_providers.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_screen.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';

/// Orchestrates the user-facing flow of turning an [Order] into a printed
/// receipt. Loads the saved printer config, calls the repository to print
/// and surfaces success / failure feedback via SnackBar / dialog.
class PrintReceiptFlow {
  PrintReceiptFlow._();

  static Receipt buildReceiptFromOrder({
    required Shop shop,
    required Order order,
    String footerMessage = 'Cảm ơn quý khách. Hẹn gặp lại!',
  }) {
    return Receipt(
      storeName: shop.name,
      address: shop.address,
      phone: shop.phone,
      receiptNumber: _formatReceiptNumber(order.id, order.createdAt),
      dateTime: order.createdAt,
      customerName: order.customerName,
      customerPhone: order.customerPhone,
      items: order.items
          .map((i) => ReceiptItem(
                productName: i.productName,
                quantity: i.quantity,
                unitPrice: i.unitPrice,
                total: i.subtotal,
                unit: i.unit,
              ))
          .toList(growable: false),
      discount: order.discount,
      total: order.totalAmount,
      paidAmount: order.paidAmount,
      remainingDebt: order.remainingAmount,
      footerMessage: footerMessage,
      note: order.note,
    );
  }

  static String _formatReceiptNumber(int orderId, DateTime createdAt) =>
      InvoiceUtils.formatInvoiceNo(orderId, createdAt);

  static Future<bool> run({
    required BuildContext context,
    required WidgetRef ref,
    required int shopId,
    required Receipt receipt,
  }) async {
    final repository = ref.read(printerRepositoryProvider);
    final configResult = await repository.getConfig(shopId);

    final config = configResult.fold((_) => null, (c) => c);
    if (config == null ||
        (config.btMacAddress == null && config.wifiIp == null)) {
      if (!context.mounted) return false;
      final goConfig = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Chưa cấu hình máy in'),
          content: const Text(
              'Bạn chưa cấu hình máy in. Vào trang cấu hình để thiết lập?'),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Để sau')),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Cấu hình')),
          ],
        ),
      );
      if (goConfig == true && context.mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
              builder: (_) => const PrinterSettingsScreen()),
        );
      }
      return false;
    }

    _showProgress(context);
    final result =
        await repository.printReceipt(config: config, receipt: receipt);
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

    return result.fold(
      (failure) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text('In thất bại: ${failure.message}'),
          ));
        }
        return false;
      },
      (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            backgroundColor: Color(0xFF0070D2),
            content: Text('Đã gửi lệnh in hóa đơn'),
          ));
        }
        return true;
      },
    );
  }

  static void _showProgress(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: SizedBox(
          width: 56,
          height: 56,
          child: CircularProgressIndicator(strokeWidth: 3),
        ),
      ),
    );
  }
}
