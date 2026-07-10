import 'package:intl/intl.dart';

class CurrencyFormatter {
  static const String locale = 'vi_VN';
  static const String symbol = 'đ';
  
  static String format(int amount) {
    final formatter = NumberFormat.currency(
      locale: locale,
      symbol: symbol,
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }
  
  static String formatCompact(int amount) {
    if (amount >= 1000000000) {
      return '${(amount / 1000000000).toStringAsFixed(1)} tỷ';
    } else if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(1)} triệu';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)} nghìn';
    }
    return format(amount);
  }
}
