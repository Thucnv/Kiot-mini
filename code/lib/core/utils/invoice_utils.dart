import 'package:intl/intl.dart';

class InvoiceUtils {
  InvoiceUtils._();

  /// Formats an invoice number based on the rule:
  /// HD-ddMMyy-XXXXX
  /// where XXXXX is the orderId padded to 5 digits, and ddMMyy is the order creation date.
  /// Example: HD-170626-00012
  static String formatInvoiceNo(int orderId, DateTime createdAt) {
    final dateStr = DateFormat('ddMMyy').format(createdAt);
    final idStr = orderId.toString().padLeft(5, '0');
    return 'HD-$dateStr-$idStr';
  }
}
