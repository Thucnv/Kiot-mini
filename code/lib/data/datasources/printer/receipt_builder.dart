import 'dart:convert';

import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';

/// Builds ESC/POS byte streams for thermal printers.
///
/// Most low-cost thermal printers do not embed the Vietnamese codepage,
/// so as a safe baseline we strip diacritics. Printers that support
/// CP1258 / CP858 can be wired up later via a printer-specific code page.
class ReceiptBuilder {
  const ReceiptBuilder();

  Future<List<int>> buildReceipt({
    required Receipt receipt,
    required PrinterPaperSize paperSize,
    bool useVietnamese = true,
  }) async {
    final profile = await CapabilityProfile.load();
    final paper = _paperSizeForEnum(paperSize);
    final gen = Generator(paper, profile);

    final bytes = <int>[];
    bytes.addAll(gen.reset());

    String t(String input) => useVietnamese ? input : _ascii(input);

    final maxCharsNormal = _maxCharsPerLine(paperSize);
    final maxCharsDouble = maxCharsNormal ~/ 2;

    for (final line in _wrapText(t(receipt.storeName), maxCharsDouble)) {
      bytes.addAll(gen.text(
        line,
        styles: const PosStyles(
          align: PosAlign.center,
          bold: true,
          height: PosTextSize.size2,
          width: PosTextSize.size2,
        ),
      ));
    }

    if ((receipt.address ?? '').isNotEmpty) {
      for (final line in _wrapText(t(receipt.address!), maxCharsNormal)) {
        bytes.addAll(gen.text(line,
            styles: const PosStyles(align: PosAlign.center)));
      }
    }
    if ((receipt.phone ?? '').isNotEmpty) {
      bytes.addAll(gen.text('DT: ${t(receipt.phone!)}',
          styles: const PosStyles(align: PosAlign.center)));
    }

    bytes.addAll(gen.hr());
    final receiptTitle = receipt.title ?? 'Hóa đơn';
    bytes.addAll(gen.text('${t(receiptTitle)}: ${t(receipt.receiptNumber)}',
        styles: const PosStyles(bold: true)));
    bytes.addAll(gen.text(
      '${t('Ngày')}: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.dateTime)}',
    ));
    if ((receipt.customerName ?? '').isNotEmpty) {
      final customerLabel = receipt.customerLabel ?? 'Khách';
      bytes.addAll(gen.text('${t(customerLabel)}: ${t(receipt.customerName!)}'));
    }
    if ((receipt.customerPhone ?? '').isNotEmpty) {
      bytes.addAll(gen.text('${t('SĐT')}: ${t(receipt.customerPhone!)}'));
    }
    bytes.addAll(gen.hr());

    for (final item in receipt.items) {
      for (final line in _wrapText(t(item.productName), maxCharsNormal)) {
        bytes.addAll(gen.text(line, styles: const PosStyles(bold: true)));
      }
      bytes.addAll(gen.row([
        PosColumn(
          text: '${item.quantity} x ${_money(item.unitPrice)}',
          width: 8,
        ),
        PosColumn(
          text: _money(item.total),
          width: 4,
          styles: const PosStyles(align: PosAlign.right),
        ),
      ]));
    }

    bytes.addAll(gen.hr());
    final totalQuantity = receipt.items.fold<int>(0, (sum, it) => sum + it.quantity);
    bytes.addAll(_kv(gen, t('Tổng số'), totalQuantity.toString(), bold: true));
    bytes.addAll(_kv(gen, t('Tổng tiền'), _money(_subtotal(receipt)), bold: true));
    if (receipt.discount > 0) {
      bytes.addAll(_kv(gen, t('Giảm giá'), '-${_money(receipt.discount)}', bold: true));
    }
    bytes.addAll(_kv(
      gen,
      t('Thanh toán'),
      _money(receipt.paidAmount),
      bold: true,
    ));
    if (receipt.remainingDebt > 0) {
      bytes.addAll(_kv(gen, t('Còn nợ'), _money(receipt.remainingDebt), bold: true));
    }
    bytes.addAll(gen.hr());

    if ((receipt.note ?? '').isNotEmpty) {
      bytes.addAll(gen.text('${t('Ghi chú')}: ${t(receipt.note!)}'));
      bytes.addAll(gen.hr());
    }

    for (final line in _wrapText(t(receipt.footerMessage), maxCharsNormal)) {
      bytes.addAll(gen.text(
        line,
        styles: const PosStyles(align: PosAlign.center),
      ));
    }
    bytes.addAll(gen.feed(2));
    bytes.addAll(gen.cut());
    return bytes;
  }

  Future<List<int>> buildTestPage({
    required PrinterPaperSize paperSize,
    required PrinterMode mode,
  }) async {
    final profile = await CapabilityProfile.load();
    final paper = _paperSizeForEnum(paperSize);
    final gen = Generator(paper, profile);
    final bytes = <int>[];
    bytes.addAll(gen.reset());
    bytes.addAll(gen.text(
      'TEST PRINT',
      styles: const PosStyles(
        align: PosAlign.center,
        bold: true,
        height: PosTextSize.size2,
        width: PosTextSize.size2,
      ),
    ));
    bytes.addAll(gen.text(
      DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()),
      styles: const PosStyles(align: PosAlign.center),
    ));
    bytes.addAll(gen.hr());
    bytes.addAll(gen.text(
      mode == PrinterMode.bluetooth ? 'Bluetooth Printer OK' : 'WiFi Printer OK',
      styles: const PosStyles(align: PosAlign.center, bold: true),
    ));
    bytes.addAll(gen.text('Paper: ${paperSize.widthMm}mm',
        styles: const PosStyles(align: PosAlign.center)));
    bytes.addAll(gen.feed(2));
    bytes.addAll(gen.cut());
    return bytes;
  }

  // --- helpers ---

  int _maxCharsPerLine(PrinterPaperSize paperSize) {
    switch (paperSize) {
      case PrinterPaperSize.mm58:
        return 32;
      case PrinterPaperSize.mm80:
      case PrinterPaperSize.a5:
      case PrinterPaperSize.a6:
      case PrinterPaperSize.a7:
      case PrinterPaperSize.a8:
        return 48;
    }
  }

  List<String> _wrapText(String text, int maxChars) {
    if (text.length <= maxChars) return [text];
    final lines = <String>[];
    var remaining = text;
    while (remaining.isNotEmpty) {
      if (remaining.length <= maxChars) {
        lines.add(remaining);
        break;
      }
      var breakAt = remaining.lastIndexOf(' ', maxChars);
      if (breakAt <= 0) breakAt = maxChars;
      lines.add(remaining.substring(0, breakAt).trimRight());
      remaining = remaining.substring(breakAt).trimLeft();
    }
    return lines;
  }

  PaperSize _paperSizeForEnum(PrinterPaperSize paperSize) {
    switch (paperSize) {
      case PrinterPaperSize.mm58:
        return PaperSize.mm58;
      case PrinterPaperSize.mm80:
        return PaperSize.mm80;
      case PrinterPaperSize.a5:
      case PrinterPaperSize.a6:
      case PrinterPaperSize.a7:
      case PrinterPaperSize.a8:
        return PaperSize.mm80;
    }
  }

  List<int> _kv(Generator gen, String left, String right, {bool bold = false}) {
    return gen.row([
      PosColumn(text: _ascii(left), width: 7, styles: PosStyles(bold: bold)),
      PosColumn(
        text: _ascii(right),
        width: 5,
        styles: PosStyles(bold: bold, align: PosAlign.right),
      ),
    ]);
  }

  int _subtotal(Receipt r) =>
      r.items.fold<int>(0, (sum, it) => sum + it.total);

  String _money(int amount) {
    return NumberFormat.decimalPattern('vi_VN').format(amount);
  }

  /// Strip Vietnamese diacritics so plain ESC/POS printers render correctly.
  String _ascii(String input) {
    const map = {
      'à': 'a', 'á': 'a', 'ả': 'a', 'ã': 'a', 'ạ': 'a',
      'ă': 'a', 'ằ': 'a', 'ắ': 'a', 'ẳ': 'a', 'ẵ': 'a', 'ặ': 'a',
      'â': 'a', 'ầ': 'a', 'ấ': 'a', 'ẩ': 'a', 'ẫ': 'a', 'ậ': 'a',
      'è': 'e', 'é': 'e', 'ẻ': 'e', 'ẽ': 'e', 'ẹ': 'e',
      'ê': 'e', 'ề': 'e', 'ế': 'e', 'ể': 'e', 'ễ': 'e', 'ệ': 'e',
      'ì': 'i', 'í': 'i', 'ỉ': 'i', 'ĩ': 'i', 'ị': 'i',
      'ò': 'o', 'ó': 'o', 'ỏ': 'o', 'õ': 'o', 'ọ': 'o',
      'ô': 'o', 'ồ': 'o', 'ố': 'o', 'ổ': 'o', 'ỗ': 'o', 'ộ': 'o',
      'ơ': 'o', 'ờ': 'o', 'ớ': 'o', 'ở': 'o', 'ỡ': 'o', 'ợ': 'o',
      'ù': 'u', 'ú': 'u', 'ủ': 'u', 'ũ': 'u', 'ụ': 'u',
      'ư': 'u', 'ừ': 'u', 'ứ': 'u', 'ử': 'u', 'ữ': 'u', 'ự': 'u',
      'ỳ': 'y', 'ý': 'y', 'ỷ': 'y', 'ỹ': 'y', 'ỵ': 'y',
      'đ': 'd',
    };
    final buf = StringBuffer();
    for (final ch in input.split('')) {
      final lower = ch.toLowerCase();
      final replacement = map[lower];
      if (replacement == null) {
        buf.write(ch);
      } else {
        buf.write(ch == lower ? replacement : replacement.toUpperCase());
      }
    }
    // Ensure single-byte encoding compatibility.
    return latin1.decode(latin1.encode(buf.toString()), allowInvalid: true);
  }
}
