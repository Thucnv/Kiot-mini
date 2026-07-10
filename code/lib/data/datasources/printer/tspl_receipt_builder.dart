import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/domain/entities/tspl_label_options.dart';

/// Builds TSPL (TSC Printer Language) command streams for label printers
/// such as the Xprinter XP-420B. These printers do NOT understand ESC/POS,
/// so receipts are emitted as TSPL `TEXT` lines on continuous media.
///
/// Layout uses a single built-in bitmap font and a fixed character grid so
/// columns align without needing TSPL2 `BLOCK`. Vietnamese diacritics are
/// stripped because built-in TSPL fonts are ASCII-only.
class TsplReceiptBuilder {
  const TsplReceiptBuilder();

  /// XP-420B prints at 203 dpi == 8 dots per millimetre.
  static const int _dotsPerMm = 8;

  /// Built-in font "3" cell: ~16 dots wide, ~24 dots tall at scale 1.
  static const int _fontWidthDots = 16;
  static const String _font = '3';

  /// Left margin in dots. A small offset prevents clipping at the left edge.
  static const int _leftMarginDots = 12;

  /// Right margin in dots. Prevents clipping at the right edge.
  static const int _rightMarginDots = 16;

  /// Printable width in dots. Use full paper width (the printer clips
  /// anything beyond the physical head automatically).
  static int _printableWidthDots(int paperWidthMm) {
    return paperWidthMm * _dotsPerMm;
  }

  Future<List<int>> buildReceipt({
    required Receipt receipt,
    required PrinterPaperSize paperSize,
    TsplMediaType media = TsplMediaType.continuous,
    double gapMm = 3.0,
    double labelHeightMm = 40.0,
    bool useVietnamese = true,
  }) async {
    final body = _LineBuffer(_cols(paperSize));
    String t(String input) => useVietnamese ? input : _ascii(input);

    body.wrapCenter(t(receipt.storeName), xScale: 2, yScale: 2);
    if ((receipt.address ?? '').isNotEmpty) {
      body.wrapCenter(t(receipt.address!), font: '2');
    }
    if ((receipt.phone ?? '').isNotEmpty) {
      body.center('DT: ${t(receipt.phone!)}', font: '2');
    }
    body.hr();
    body.left('${t('Hóa đơn')}: ${t(receipt.receiptNumber)}');
    body.left('${t('Ngày')}: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.dateTime)}');
    if ((receipt.customerName ?? '').isNotEmpty) {
      body.left('${t('Khách')}: ${t(receipt.customerName!)}');
    }
    if ((receipt.customerPhone ?? '').isNotEmpty) {
      body.left('${t('SĐT')}: ${t(receipt.customerPhone!)}');
    }
    body.hr();

    for (final item in receipt.items) {
      body.wrapLeft(t(item.productName));
      body.row('${item.quantity} x ${_money(item.unitPrice)}', _money(item.total));
    }

    body.hr();
    final totalQuantity = receipt.items.fold<int>(0, (sum, it) => sum + it.quantity);
    body.row(t('Tổng số'), totalQuantity.toString());
    body.row(t('Tổng tiền'), _money(_subtotal(receipt)));
    if (receipt.discount > 0) {
      body.row(t('Giảm giá'), '-${_money(receipt.discount)}');
    }
    body.row(t('Thanh toán'), _money(receipt.paidAmount));
    if (receipt.remainingDebt > 0) {
      body.row(t('Còn nợ'), _money(receipt.remainingDebt));
    }
    body.hr();

    if ((receipt.note ?? '').isNotEmpty) {
      body.left(t('Ghi chú:'), font: '3');
      body.wrapLeft(t(receipt.note!), font: '2');
      body.hr();
    }

    body.wrapCenter(t(receipt.footerMessage), font: '2');

    return _render(body, paperSize, media, gapMm, labelHeightMm, useVietnamese: useVietnamese);
  }

  /// Builds a label sized exactly to [options] (width/height in inches) with
  /// the chosen print darkness ([TsplLabelOptions.density]) and orientation
  /// ([TsplLabelOptions.direction]). Used by the editable label preview.
  Future<List<int>> buildLabel({
    required Receipt receipt,
    required TsplLabelOptions options,
    required PrinterConfig config,
    bool useVietnamese = true,
  }) async {
    final cols = _colsForWidthMm(options.widthMm);
    final body = _LineBuffer(cols);
    String t(String input) => useVietnamese ? input : _ascii(input);

    body.wrapCenter(t(receipt.storeName), xScale: 2, yScale: 2);
    if ((receipt.address ?? '').isNotEmpty) {
      body.wrapCenter(t(receipt.address!), font: '2');
    }
    if ((receipt.phone ?? '').isNotEmpty) {
      body.center('DT: ${t(receipt.phone!)}', font: '2');
    }
    body.hr();
    body.left('${t('Hóa đơn')}: ${t(receipt.receiptNumber)}');
    body.left('${t('Ngày')}: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.dateTime)}');
    if ((receipt.customerName ?? '').isNotEmpty) {
      body.left('${t('Khách')}: ${t(receipt.customerName!)}');
    }
    if ((receipt.customerPhone ?? '').isNotEmpty) {
      body.left('${t('SĐT')}: ${t(receipt.customerPhone!)}');
    }
    body.hr();
    for (final item in receipt.items) {
      body.wrapLeft(t(item.productName));
      body.row('${item.quantity} x ${_money(item.unitPrice)}', _money(item.total));
    }
    body.hr();
    final totalQuantity = receipt.items.fold<int>(0, (sum, it) => sum + it.quantity);
    body.row(t('Tổng số'), totalQuantity.toString());
    body.row(t('Tổng tiền'), _money(_subtotal(receipt)));
    if (receipt.discount > 0) {
      body.row(t('Giảm giá'), '-${_money(receipt.discount)}');
    }
    body.row(t('Thanh toán'), _money(receipt.paidAmount));
    if (receipt.remainingDebt > 0) {
      body.row(t('Còn nợ'), _money(receipt.remainingDebt));
    }
    body.hr();

    if ((receipt.note ?? '').isNotEmpty) {
      body.left(t('Ghi chú:'), font: '3');
      body.wrapLeft(t(receipt.note!), font: '2');
      body.hr();
    }

    body.wrapCenter(t(receipt.footerMessage), font: '2');

    return _renderLabel(body, options, config, useVietnamese: useVietnamese);
  }

  /// Calculates the label content height in dots based on the width (in mm)
  /// and word-wrap rules. Used by the editable preview to determine continuous height.
  int calculateLabelHeightDots({
    required Receipt receipt,
    required double widthMm,
    bool useVietnamese = true,
  }) {
    final cols = _colsForWidthMm(widthMm);
    final body = _LineBuffer(cols);
    String t(String input) => useVietnamese ? input : _ascii(input);

    body.wrapCenter(t(receipt.storeName), xScale: 2, yScale: 2);
    if ((receipt.address ?? '').isNotEmpty) {
      body.wrapCenter(t(receipt.address!), font: '2');
    }
    if ((receipt.phone ?? '').isNotEmpty) {
      body.center('DT: ${t(receipt.phone!)}', font: '2');
    }
    body.hr();
    body.left('${t('Hóa đơn')}: ${t(receipt.receiptNumber)}');
    body.left('${t('Ngày')}: ${DateFormat('dd/MM/yyyy HH:mm').format(receipt.dateTime)}');
    if ((receipt.customerName ?? '').isNotEmpty) {
      body.left('${t('Khách')}: ${t(receipt.customerName!)}');
    }
    if ((receipt.customerPhone ?? '').isNotEmpty) {
      body.left('${t('SĐT')}: ${t(receipt.customerPhone!)}');
    }
    body.hr();
    for (final item in receipt.items) {
      body.wrapLeft(t(item.productName));
      body.row('${item.quantity} x ${_money(item.unitPrice)}', _money(item.total));
    }
    body.hr();
    final totalQuantity = receipt.items.fold<int>(0, (sum, it) => sum + it.quantity);
    body.row(t('Tổng số'), totalQuantity.toString());
    body.row(t('Tổng tiền'), _money(_subtotal(receipt)));
    if (receipt.discount > 0) {
      body.row(t('Giảm giá'), '-${_money(receipt.discount)}');
    }
    body.row(t('Thanh toán'), _money(receipt.paidAmount));
    if (receipt.remainingDebt > 0) {
      body.row(t('Còn nợ'), _money(receipt.remainingDebt));
    }
    body.hr();

    if ((receipt.note ?? '').isNotEmpty) {
      body.left(t('Ghi chú:'), font: '3');
      body.wrapLeft(t(receipt.note!), font: '2');
      body.hr();
    }

    body.wrapCenter(t(receipt.footerMessage), font: '2');

    return body.heightDots;
  }

  Future<List<int>> buildTestPage({
    required PrinterPaperSize paperSize,
    TsplMediaType media = TsplMediaType.continuous,
    double gapMm = 3.0,
    double labelHeightMm = 40.0,
  }) async {
    final body = _LineBuffer(_cols(paperSize));
    body.center('TEST PRINT', xScale: 2, yScale: 2);
    body.center(DateFormat('dd/MM/yyyy HH:mm:ss').format(DateTime.now()));
    body.hr();
    body.center('TSPL Printer OK');
    body.center('Paper: ${paperSize.widthMm}mm');
    return _render(body, paperSize, media, gapMm, labelHeightMm);
  }

  /// Number of monospace columns that fit within the printable width.
  int _cols(PrinterPaperSize paperSize) {
    final usable = _printableWidthDots(paperSize.widthMm) - _leftMarginDots - _rightMarginDots;
    return usable ~/ _fontWidthDots;
  }

  /// Number of monospace columns for an arbitrary printable width in mm.
  int _colsForWidthMm(double widthMm) {
    final usable = _printableWidthDots(widthMm.floor()) - _leftMarginDots - _rightMarginDots;
    final cols = usable ~/ _fontWidthDots;
    return cols < 8 ? 8 : cols;
  }

  // --- rendering ---

  List<int> _render(
    _LineBuffer body,
    PrinterPaperSize paperSize,
    TsplMediaType media,
    double gapMm,
    double labelHeightMm, {
    bool useVietnamese = false,
  }) {
    const topMargin = 16;
    const bottomMargin = 24;
    const feedMargin = 80;
    final contentMm =
        ((topMargin + body.heightDots + bottomMargin + feedMargin) / _dotsPerMm).ceil();

    // Gap (die-cut) media: each bill occupies one fixed-size label so the
    // printer's gap sensor can register every label. Continuous media: the
    // bill length is variable, so size the page to the content + extra feed.
    final isGap = media == TsplMediaType.gap;
    final heightMm = isGap ? labelHeightMm.ceil() : contentMm;

    final sb = StringBuffer();
    sb.write('SIZE ${paperSize.widthMm} mm, $heightMm mm\r\n');
    if (isGap) {
      sb.write('GAP ${_mm(gapMm)} mm, 0 mm\r\n');
    } else {
      sb.write('GAP 0 mm, 0 mm\r\n');
    }
    sb.write('DIRECTION 1\r\n');
    if (useVietnamese) sb.write('CODEPAGE UTF-8\r\n');
    sb.write('CLS\r\n');

    var y = topMargin;
    for (final line in body.lines) {
      sb.write(
        'TEXT $_leftMarginDots,$y,"${line.font}",0,${line.xScale},${line.yScale},"${_escape(line.text)}"\r\n',
      );
      y += line.advanceDots;
    }
    sb.write('PRINT 1,1\r\n');
    return useVietnamese ? utf8.encode(sb.toString()) : latin1.encode(sb.toString());
  }

  /// Renders a fixed-size label. The label height comes from
  /// [TsplLabelOptions.heightInch] (or is trimmed to the content when
  /// [TsplLabelOptions.cropTight] is set). `DENSITY`, `DIRECTION` and `MIRROR`
  /// are emitted from the chosen options.
  List<int> _renderLabel(_LineBuffer body, TsplLabelOptions options, PrinterConfig config, {bool useVietnamese = false}) {
    const topMargin = 32;
    const bottomMargin = 24;
    const feedMargin = 80;

    final isContinuous = config.tsplMedia == TsplMediaType.continuous;

    final int heightMm;
    if (isContinuous) {
      heightMm = ((topMargin + body.heightDots + bottomMargin + feedMargin) / _dotsPerMm).ceil();
    } else {
      final contentMm = ((topMargin + body.heightDots + bottomMargin) / _dotsPerMm).ceil();
      final fullMm = options.heightMm.ceil();
      heightMm = options.cropTight
          ? (contentMm < fullMm ? contentMm : fullMm)
          : fullMm;
    }

    final widthMm = options.widthMm;
    final density = options.density.clamp(0, 15);

    final sb = StringBuffer();
    sb.write('SIZE ${widthMm.toStringAsFixed(2)} mm, $heightMm mm\r\n');
    // Use config gap settings for proper paper cutting
    if (config.tsplMedia == TsplMediaType.gap) {
      sb.write('GAP ${config.tsplGapMm.toStringAsFixed(2)} mm, 0 mm\r\n');
    } else {
      sb.write('GAP 0 mm, 0 mm\r\n');
    }
    sb.write('DENSITY $density\r\n');
    sb.write('DIRECTION ${options.direction.tsplDirection}\r\n');
    sb.write('MIRROR ${options.direction.tsplMirror}\r\n');
    if (useVietnamese) sb.write('CODEPAGE UTF-8\r\n');
    sb.write('CLS\r\n');

    var y = topMargin;
    for (final line in body.lines) {
      sb.write(
        'TEXT $_leftMarginDots,$y,"${line.font}",0,${line.xScale},${line.yScale},"${_escape(line.text)}"\r\n',
      );
      y += line.advanceDots;
    }
    sb.write('PRINT 1,1\r\n');
    return useVietnamese ? utf8.encode(sb.toString()) : latin1.encode(sb.toString());
  }

  /// Formats a millimetre value for TSPL, trimming a trailing ".0".
  String _mm(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(2);

  int _subtotal(Receipt r) => r.items.fold<int>(0, (sum, it) => sum + it.total);

  String _money(int amount) => NumberFormat.decimalPattern('vi_VN').format(amount);

  /// Escape characters that would break a TSPL quoted string.
  String _escape(String input) => input.replaceAll('"', "'").replaceAll('\\', '/');

  /// Strip Vietnamese diacritics so built-in TSPL fonts render correctly.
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
    return latin1.decode(latin1.encode(buf.toString()), allowInvalid: true);
  }
}

class _TsplLine {
  _TsplLine(this.text, {this.xScale = 1, this.yScale = 1, this.font = '3'});

  final String text;
  final int xScale;
  final int yScale;
  final String font;

  int get advanceDots {
    switch (font) {
      case '1':
        return 14 * yScale;
      case '2':
        return 22 * yScale;
      case '4':
        return 36 * yScale;
      case '5':
        return 52 * yScale;
      case '3':
      default:
        return 28 * yScale;
    }
  }
}

/// Accumulates monospace text lines and tracks total height in dots.
class _LineBuffer {
  _LineBuffer(this.cols);

  final int cols;
  final List<_TsplLine> lines = [];

  int get heightDots => lines.fold<int>(0, (sum, l) => sum + l.advanceDots);

  static int _getFontWidth(String font) {
    switch (font) {
      case '1': return 8;
      case '2': return 12;
      case '4': return 24;
      case '5': return 32;
      case '3':
      default:
        return 16;
    }
  }

  int _getLineCols(String font, int xScale) {
    final usableWidthDots = cols * 16;
    final charWidthDots = _getFontWidth(font) * xScale;
    final lineCols = usableWidthDots ~/ charWidthDots;
    return lineCols < 1 ? 1 : lineCols;
  }

  void left(String text, {int xScale = 1, int yScale = 1, String font = '3'}) {
    lines.add(_TsplLine(_clip(text, xScale, font: font), xScale: xScale, yScale: yScale, font: font));
  }

  void center(String text, {int xScale = 1, int yScale = 1, String font = '3'}) {
    final lineCols = _getLineCols(font, xScale);
    final t = _clip(text, xScale, font: font);
    final pad = ((lineCols - t.length) / 2).floor();
    lines.add(_TsplLine('${' ' * (pad < 0 ? 0 : pad)}$t', xScale: xScale, yScale: yScale, font: font));
  }

  void row(String leftText, String rightText, {int xScale = 1, int yScale = 1, String font = '3'}) {
    final totalChars = _getLineCols(font, xScale);
    final gap = 2;
    final maxLeft = totalChars - rightText.length - gap;
    var l = leftText.length > maxLeft ? leftText.substring(0, maxLeft.clamp(0, leftText.length)) : leftText;
    final padding = totalChars - l.length - rightText.length;
    final line = '$l${' ' * (padding < 1 ? 1 : padding)}$rightText';
    lines.add(_TsplLine(line, xScale: xScale, yScale: yScale, font: font));
  }

  void hr({int xScale = 1, int yScale = 1, String font = '3'}) {
    final lineCols = _getLineCols(font, xScale);
    lines.add(_TsplLine('-' * lineCols, xScale: xScale, yScale: yScale, font: font));
  }

  void wrapLeft(String text, {int xScale = 1, int yScale = 1, String font = '3'}) {
    final lineCols = _getLineCols(font, xScale);
    for (final line in _wrap(text, lineCols)) {
      lines.add(_TsplLine(line, xScale: xScale, yScale: yScale, font: font));
    }
  }

  void wrapCenter(String text, {int xScale = 1, int yScale = 1, String font = '3'}) {
    final lineCols = _getLineCols(font, xScale);
    for (final line in _wrap(text, lineCols)) {
      final pad = ((lineCols - line.length) / 2).floor();
      lines.add(_TsplLine('${' ' * (pad < 0 ? 0 : pad)}$line', xScale: xScale, yScale: yScale, font: font));
    }
  }

  List<String> _wrap(String text, int maxCols) {
    if (text.length <= maxCols) return [text];
    final result = <String>[];
    var remaining = text;
    while (remaining.isNotEmpty) {
      if (remaining.length <= maxCols) {
        result.add(remaining);
        break;
      }
      var breakAt = remaining.lastIndexOf(' ', maxCols);
      if (breakAt <= 0) breakAt = maxCols;
      result.add(remaining.substring(0, breakAt).trimRight());
      remaining = remaining.substring(breakAt).trimLeft();
    }
    return result;
  }

  String _clip(String text, int xScale, {String font = '3'}) {
    final lineCols = _getLineCols(font, xScale);
    return text.length > lineCols ? text.substring(0, lineCols) : text;
  }
}
