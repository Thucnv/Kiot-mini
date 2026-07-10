import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/data/datasources/printer/tspl_receipt_builder.dart';
import 'package:kiotpro_pos/data/di/printer_providers.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/domain/entities/tspl_label_options.dart';

/// Editable preview shown before printing a TSPL label. Lets the user pick
/// the paper size (inches), feed direction and print density, then sends the
/// label to the configured printer. Pops with `true` once a label is sent.
class LabelPreviewScreen extends ConsumerStatefulWidget {
  const LabelPreviewScreen({
    super.key,
    required this.receipt,
    required this.config,
    this.initialOptions,
    this.quantity = 1,
  });

  final Receipt receipt;
  final PrinterConfig config;
  final TsplLabelOptions? initialOptions;
  final int quantity;

  @override
  ConsumerState<LabelPreviewScreen> createState() => _LabelPreviewScreenState();
}

class _LabelPreviewScreenState extends ConsumerState<LabelPreviewScreen> {
  static const _primary = Color(0xFF0070D2);
  static const _header = Color(0xFF0058A7);
  static const _neutral = Color(0xFF475569);
  static const _muted = Color(0xFF94A3B8);

  late TsplLabelOptions _options;
  bool _printing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialOptions != null) {
      _options = widget.initialOptions!;
    } else {
      // Convert config paper size (mm) to inches for default options
      final widthInch = widget.config.paperSize.widthMm / 25.4;
      final heightInch = widget.config.paperSize.heightMm / 25.4;
      _options = TsplLabelOptions(
        widthInch: widthInch,
        heightInch: widget.config.tsplMedia == TsplMediaType.continuous
            ? 6.0 // Temporary placeholder
            : (heightInch > 0 ? heightInch : 6.0),
      );
    }

    if (widget.config.tsplMedia == TsplMediaType.continuous && widget.initialOptions == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _updateOptions(_options);
        }
      });
    }
  }

  void _updateOptions(TsplLabelOptions newOptions) {
    if (widget.config.tsplMedia == TsplMediaType.continuous) {
      final TsplReceiptBuilder builder = ref.read(tsplReceiptBuilderProvider);
      final heightDots = builder.calculateLabelHeightDots(
        receipt: widget.receipt,
        widthMm: newOptions.widthMm,
        useVietnamese: widget.config.useVietnamese,
      );
      const topMargin = 32;
      const bottomMargin = 24;
      const feedMargin = 80;
      final heightMm = ((topMargin + heightDots + bottomMargin + feedMargin) / 8.0).ceil();
      newOptions = newOptions.copyWith(heightInch: heightMm / 25.4);
    }
    setState(() => _options = newOptions);
  }

  String _money(int amount) =>
      NumberFormat.decimalPattern('vi_VN').format(amount);

  int get _subtotal =>
      widget.receipt.items.fold<int>(0, (s, i) => s + i.total);

  bool get _isCustom {
    if (widget.config.tsplMedia == TsplMediaType.continuous) {
      return true;
    }
    return !LabelPaperPreset.presets.any((p) =>
        p.widthInch == _options.widthInch && p.heightInch == _options.heightInch);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF3F8),
      appBar: AppBar(
        backgroundColor: _header,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        centerTitle: true,
        title: Text(
          'Xem trước & in tem',
          style: GoogleFonts.inter(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
                child: Column(
                  children: [
                    _buildPreview(),
                    if (widget.config.tsplMedia != TsplMediaType.continuous) ...[
                      const SizedBox(height: 24),
                      _buildSizePresets(),
                    ],
                    const SizedBox(height: 20),
                    _buildDirectionRow(),
                    const SizedBox(height: 16),
                    _buildClarityRow(),
                    if (widget.config.tsplMedia != TsplMediaType.continuous) ...[
                      const SizedBox(height: 16),
                      _buildCropRow(),
                    ],
                  ],
                ),
              ),
            ),
            _buildPrintBar(),
          ],
        ),
      ),
    );
  }

  // --- Preview ---------------------------------------------------------------

  Widget _buildPreview() {
    final dir = _options.direction;
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        const maxH = 320.0;
        var w = maxW;
        var h = w / _options.aspectRatio;
        if (h > maxH) {
          h = maxH;
          w = h * _options.aspectRatio;
        }
        return Column(
          children: [
            Text('${_fmtInch(_options.widthInch)} in',
                style: GoogleFonts.inter(fontSize: 12, color: _muted)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Center(
                  child: Container(
                    width: w,
                    height: h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4)),
                      ],
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..scale(dir.tsplMirror == 1 ? -1.0 : 1.0, 1.0, 1.0),
                      child: RotatedBox(
                        quarterTurns: dir.previewQuarterTurns,
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: DefaultTextStyle(
                            style: GoogleFonts.robotoMono(
                                fontSize: 10,
                                color: const Color(0xFF1E293B),
                                height: 1.3),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: _previewLines(),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                RotatedBox(
                  quarterTurns: 1,
                  child: Text('${_fmtInch(_options.heightInch)} in',
                      style: GoogleFonts.inter(fontSize: 12, color: _muted)),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  List<Widget> _previewLines() {
    final r = widget.receipt;
    final lines = <Widget>[];
    lines.add(_center(r.storeName,
        style: GoogleFonts.robotoMono(
            fontSize: 13, fontWeight: FontWeight.w700)));
    if ((r.address ?? '').isNotEmpty) lines.add(_center(r.address!,
        style: GoogleFonts.robotoMono(fontSize: 8)));
    if ((r.phone ?? '').isNotEmpty) lines.add(_center('DT: ${r.phone!}',
        style: GoogleFonts.robotoMono(fontSize: 8)));
    lines.add(const _DashDivider());
    lines.add(Text('Hoa don: ${r.receiptNumber}',
        style: const TextStyle(fontWeight: FontWeight.w700)));
    lines.add(Text(
        'Ngay: ${DateFormat('dd/MM/yyyy HH:mm').format(r.dateTime)}'));
    if ((r.customerName ?? '').isNotEmpty) {
      lines.add(Text('Khach: ${r.customerName!}'));
    }
    if ((r.customerPhone ?? '').isNotEmpty) {
      lines.add(Text('SDT: ${r.customerPhone!}'));
    }
    lines.add(const _DashDivider());
    for (final item in r.items) {
      lines.add(Text(item.unit != null && item.unit!.isNotEmpty ? '${item.productName} (${item.unit})' : item.productName,
          style: const TextStyle(fontWeight: FontWeight.w600)));
      lines.add(Row(children: [
        Expanded(child: Text('${item.quantity} x ${_money(item.unitPrice)}')),
        Text(_money(item.total)),
      ]));
    }
    lines.add(const _DashDivider());
    final totalQuantity = r.items.fold<int>(0, (s, i) => s + i.quantity);
    lines.add(_kv('Tong so', totalQuantity.toString(), bold: true));
    lines.add(_kv('Tong tien', _money(_subtotal), bold: true));
    if (r.discount > 0) lines.add(_kv('Giam gia', '-${_money(r.discount)}', bold: true));
    lines.add(_kv('Thanh toan', _money(r.paidAmount), bold: true));
    if (r.remainingDebt > 0) {
      lines.add(_kv('Con no', _money(r.remainingDebt), bold: true));
    }
    lines.add(const _DashDivider());
    if ((r.note ?? '').isNotEmpty) {
      lines.add(const Text('Ghi chú:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 10)));
      lines.add(Text(r.note!, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 8)));
      lines.add(const _DashDivider());
    }
    lines.add(_center(r.footerMessage,
        style: const TextStyle(fontWeight: FontWeight.w600)));
    return lines;
  }

  Widget _center(String text, {TextStyle? style}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Text(text, textAlign: TextAlign.center, style: style),
      );

  Widget _kv(String left, String right, {bool bold = false}) {
    final style =
        TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w400);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1),
      child: Row(children: [
        Expanded(child: Text(left, style: style)),
        Text(right, style: style),
      ]),
    );
  }

  // --- Controls --------------------------------------------------------------

  Widget _buildSizePresets() {
    final cards = <Widget>[
      for (final p in LabelPaperPreset.presets)
        _presetCard(
          label: p.label,
          selected: !_isCustom &&
              p.widthInch == _options.widthInch &&
              p.heightInch == _options.heightInch,
          onTap: () => _updateOptions(_options.copyWith(
              widthInch: p.widthInch, heightInch: p.heightInch)),
        ),
      _presetCard(
        label: 'Tùy chỉnh',
        icon: Icons.crop_free,
        selected: _isCustom,
        onTap: _openCustomDialog,
      ),
    ];
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 0.95,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: cards,
    );
  }

  Widget _presetCard({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    IconData? icon,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(
            color: selected ? _primary : const Color(0xFFE2E8F0),
            width: selected ? 1.5 : 1,
            style: icon != null ? BorderStyle.solid : BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: selected ? _primary : _neutral),
              const SizedBox(height: 4),
            ],
            Text(
              label,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: selected ? _primary : _neutral,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectionRow() {
    return _controlRow(
      'Hướng giấy',
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final d in LabelDirection.values)
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: _directionButton(d),
              ),
          ],
        ),
      ),
    );
  }

  Widget _directionButton(LabelDirection d) {
    final selected = _options.direction == d;
    final mirror = d.tsplMirror == 1;
    return InkWell(
      onTap: () => _updateOptions(_options.copyWith(direction: d)),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 44,
        height: 40,
        decoration: BoxDecoration(
          color: selected ? _primary : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..scale(mirror ? -1.0 : 1.0, 1.0, 1.0),
          child: RotatedBox(
            quarterTurns: d.previewQuarterTurns,
            child: Icon(Icons.text_rotation_none,
                size: 20,
                color: selected ? Colors.white : _neutral),
          ),
        ),
      ),
    );
  }

  Widget _buildClarityRow() {
    return _controlRow(
      'Độ đậm',
      Row(
        children: [
          Expanded(
            child: SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 3,
                activeTrackColor: _primary,
                thumbColor: _primary,
              ),
              child: Slider(
                value: _options.density.toDouble(),
                min: 0,
                max: 15,
                divisions: 15,
                label: '${_options.density}',
                onChanged: (v) => _updateOptions(_options.copyWith(density: v.round())),
              ),
            ),
          ),
          _stepperButton(Icons.remove, () {
            if (_options.density > 0) {
              _updateOptions(_options.copyWith(density: _options.density - 1));
            }
          }),
          SizedBox(
            width: 28,
            child: Text('${_options.density}',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 14, fontWeight: FontWeight.w700)),
          ),
          _stepperButton(Icons.add, () {
            if (_options.density < 15) {
              _updateOptions(_options.copyWith(density: _options.density + 1));
            }
          }),
        ],
      ),
    );
  }

  Widget _buildCropRow() {
    return _controlRow(
      'Cắt theo nội dung',
      Switch(
        value: _options.cropTight,
        activeTrackColor: _primary,
        activeThumbColor: Colors.white,
        onChanged: (v) =>
            _updateOptions(_options.copyWith(cropTight: v)),
      ),
    );
  }

  Widget _controlRow(String label, Widget control) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(label,
                style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B))),
          ),
          Expanded(
            flex: 7,
            child: control,
          ),
        ],
      ),
    );
  }

  Widget _stepperButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, size: 18, color: _neutral),
      ),
    );
  }

  Widget _buildPrintBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SafeArea(
        top: false,
        child: ElevatedButton.icon(
          onPressed: _printing ? null : _print,
          icon: _printing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.print),
          label: Text(
            _printing ? 'Đang in...' : 'In tem',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  // --- Actions ---------------------------------------------------------------

  Future<void> _openCustomDialog() async {
    final isContinuous = widget.config.tsplMedia == TsplMediaType.continuous;
    final wController =
        TextEditingController(text: _fmtInch(_options.widthInch));
    final hController =
        TextEditingController(text: isContinuous ? 'Tự động' : _fmtInch(_options.heightInch));
    final result = await showDialog<TsplLabelOptions>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Khổ tùy chỉnh (inch)'),
          content: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: wController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(labelText: 'Rộng'),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 8),
                child: Text('x'),
              ),
              Expanded(
                child: TextField(
                  controller: hController,
                  enabled: !isContinuous,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                  ],
                  decoration: const InputDecoration(labelText: 'Cao'),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx), child: const Text('Hủy')),
            FilledButton(
              onPressed: () {
                final w = double.tryParse(wController.text.trim());
                final h = isContinuous ? _options.heightInch : double.tryParse(hController.text.trim());
                if (w == null || h == null || w <= 0 || h <= 0) {
                  Navigator.pop(ctx);
                  return;
                }
                Navigator.pop(
                  ctx,
                  _options.copyWith(
                    widthInch: w.clamp(1, 8).toDouble(),
                    heightInch: h,
                  ),
                );
              },
              child: const Text('Áp dụng'),
            ),
          ],
        );
      },
    );
    if (result != null && mounted) _updateOptions(result);
  }

  Future<void> _print() async {
    setState(() => _printing = true);
    try {
      final repo = ref.read(printerRepositoryProvider);
      var sent = 0;
      for (var i = 0; i < widget.quantity; i++) {
        final result = await repo.printLabel(
          config: widget.config,
          receipt: widget.receipt,
          options: _options,
        );
        final ok = result.fold((_) => false, (_) => true);
        if (!ok) {
          if (!mounted) return;
          final msg = result.fold((f) => f.message, (_) => '');
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: const Color(0xFFDC2626),
            content: Text('In thất bại (bản ${i + 1}/${widget.quantity}): $msg'),
          ));
          return;
        }
        sent++;
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: const Color(0xFF0058A7),
        content: Text(widget.quantity > 1 ? 'Đã gửi lệnh in $sent bản' : 'Đã gửi lệnh in tem'),
      ));
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  String _fmtInch(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

class _DashDivider extends StatelessWidget {
  const _DashDivider();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 2),
        child: Text('--------------------------------',
            maxLines: 1, overflow: TextOverflow.clip),
      );
}
