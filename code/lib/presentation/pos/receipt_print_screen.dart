import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/data/di/printer_providers.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/printer/label_preview_screen.dart';
import 'package:kiotpro_pos/presentation/printer/print_receipt_flow.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_screen.dart';
import 'package:kiotpro_pos/presentation/printer/receipt_preview_screen.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptPrintScreen extends ConsumerStatefulWidget {
  final Order order;
  final bool returnToLandscape;

  const ReceiptPrintScreen({
    super.key,
    required this.order,
    this.returnToLandscape = true,
  });

  @override
  ConsumerState<ReceiptPrintScreen> createState() => _ReceiptPrintScreenState();
}

class _ReceiptPrintScreenState extends ConsumerState<ReceiptPrintScreen> {
  int _printQuantity = 1;
  PrinterMode _selectedMode = PrinterMode.bluetooth;
  PrinterType _selectedPrinterType = PrinterType.thermal;
  PrinterConfig? _config;
  bool _loadingConfig = true;
  bool _printing = false;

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
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPrinterConfig());
  }

  Future<void> _loadPrinterConfig() async {
    final shop = ref.read(authNotifierProvider).currentShop;
    if (shop == null) {
      if (mounted) setState(() => _loadingConfig = false);
      return;
    }
    final result =
        await ref.read(printerRepositoryProvider).getConfig(shop.id);
    if (!mounted) return;
    setState(() {
      _loadingConfig = false;
      _config = result.fold((_) => null, (c) => c);
      if (_config != null) {
        _selectedMode = _config!.mode;
        _selectedPrinterType = _config!.type;
      }
    });
  }

  Future<void> _openPrinterSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PrinterSettingsScreen()),
    );
    await _loadPrinterConfig();
  }

  @override
  void dispose() {
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0).format(amount).trim();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop && widget.returnToLandscape) {
          SystemChrome.setPreferredOrientations([
            DeviceOrientation.landscapeLeft,
            DeviceOrientation.landscapeRight,
          ]);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FB),
        appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0058A7)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'In hóa đơn',
          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B)),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert, color: Color(0xFF1E293B)),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Top Info Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: widget.order.id == 0 
                        ? const Color(0xFFFEF2F2) 
                        : (widget.order.paymentStatus == 'paid' || widget.order.paymentStatus == 'fully_collected' 
                            ? const Color(0xFFC6F6D5) 
                            : const Color(0xFFFFF7ED)), 
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    widget.order.id == 0 
                        ? 'Phiếu tạm' 
                        : (widget.order.paymentStatus == 'paid' || widget.order.paymentStatus == 'fully_collected' 
                            ? 'Đã thanh toán' 
                            : (widget.order.paymentStatus == 'partial' ? 'Tạm ứng' : 'Chưa thanh toán')),
                    style: GoogleFonts.inter(
                      fontSize: 12, 
                      fontWeight: FontWeight.w700, 
                      color: widget.order.id == 0 
                          ? const Color(0xFF991B1B) 
                          : (widget.order.paymentStatus == 'paid' || widget.order.paymentStatus == 'fully_collected' 
                              ? const Color(0xFF22543D) 
                              : const Color(0xFF9A3412)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Receipt Preview Card
                  _buildReceiptPreview(),
                  
                  const SizedBox(height: 24),
                  
                  // Printer Configuration
                  _buildSectionTitle(Icons.settings, 'Cấu hình in'),
                  const SizedBox(height: 12),
                  
                  _buildPrinterTypeSelector(),
                  const SizedBox(height: 8),
                  
                  if (_selectedPrinterType == PrinterType.office) ...[
                    _buildOfficeOption(),
                    const SizedBox(height: 8),
                  ] else ...[
                    _buildPrinterOption(
                      _btTitle(),
                      _btStatus(),
                      Icons.bluetooth,
                      PrinterMode.bluetooth,
                      enabled: _config?.btMacAddress != null,
                    ),
                    const SizedBox(height: 8),
                    _buildPrinterOption(
                      _wifiTitle(),
                      _wifiStatus(),
                      Icons.print,
                      PrinterMode.wifi,
                      enabled: _config?.wifiIp != null,
                    ),
                    const SizedBox(height: 8),
                  ],
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: _openPrinterSettings,
                      icon: const Icon(Icons.settings, size: 16, color: Color(0xFF0058A7)),
                      label: Text(
                        _config == null ? 'Cấu hình máy in' : 'Chỉnh sửa cấu hình',
                        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF0058A7)),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Quantity Selector
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Số lượng bản in', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B))),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFCBD5E1)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              onPressed: () => setState(() { if (_printQuantity > 1) _printQuantity--; }),
                            ),
                            Text(
                              _printQuantity.toString().padLeft(2, '0'),
                              style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              onPressed: () => setState(() => _printQuantity++),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  

                  
                  const SizedBox(height: 24),
                  
                  // Notification Box
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFE0F2FE), borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info, color: Color(0xFF0284C7), size: 20),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Nếu không tìm thấy máy in, vui lòng kiểm tra kết nối Bluetooth hoặc kết nối mạng LAN của máy in nhiệt. Đảm bảo giấy in còn đủ.',
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF0369A1), height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          
          // Bottom Actions
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _printing ? null : _printNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0058A7),
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    elevation: 0,
                  ),
                  child: _printing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.print, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              _selectedPrinterType == PrinterType.office
                                  ? 'In hóa đơn (Máy in văn phòng)'
                                  : 'In hóa đơn (${_selectedMode == PrinterMode.bluetooth ? 'Bluetooth' : 'WiFi'})',
                              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _exportPdf,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    side: const BorderSide(color: Color(0xFF0058A7)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.picture_as_pdf, size: 20, color: Color(0xFF0058A7)),
                      const SizedBox(width: 8),
                      Text('Xuất file PDF', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF0058A7))),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        height: 60,
        decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildBottomNavAction(Icons.settings, 'Cài đặt in', true, _openPrinterSettings),
            _buildBottomNavAction(Icons.print, 'In ngay', false, _printing ? null : _printNow),
          ],
        ),
      ),
    ),
  );
}

  Widget _buildReceiptPreview() {
    final shop = ref.watch(authNotifierProvider).currentShop;
    final shopName = (shop?.name.trim().isNotEmpty ?? false) ? shop!.name : 'KiotPro Coffee';
    final shopAddress = (shop?.address?.trim().isNotEmpty ?? false) ? shop!.address! : '123 Đường Láng, Đống Đa, Hà Nội';
    final shopPhone = (shop?.phone.trim().isNotEmpty ?? false) ? shop!.phone : '0987.654.321';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 5))],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(shopName, style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w700, color: const Color(0xFF0058A7))),
          const SizedBox(height: 4),
          Text(shopAddress, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
          Text('Hotline: $shopPhone', style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B))),
          const SizedBox(height: 16),
          const Divider(thickness: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          _buildReceiptRow('Số hóa đơn:', InvoiceUtils.formatInvoiceNo(widget.order.id, widget.order.createdAt)),
          _buildReceiptRow('Ngày:', DateFormat('dd/MM/yyyy HH:mm').format(widget.order.createdAt)),
          _buildReceiptRow('Thu ngân:', (shop?.ownerName.trim().isNotEmpty ?? false) ? shop!.ownerName : '—'),
          if (widget.order.customerName.isNotEmpty)
            _buildReceiptRow('Khách hàng:', widget.order.customerName),
          if (widget.order.customerPhone.isNotEmpty)
            _buildReceiptRow('Số điện thoại:', widget.order.customerPhone),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(flex: 3, child: Text('Tên món', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700))),
              Expanded(child: Text('SL', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700))),
              Expanded(flex: 2, child: Text('T.Tiền', textAlign: TextAlign.right, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700))),
            ],
          ),
          const SizedBox(height: 8),
          const Divider(thickness: 0.5, color: Color(0xFFF1F5F9)),
          ...widget.order.items.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(flex: 3, child: Text(item.unit != null && item.unit!.isNotEmpty ? '${item.productName} (${item.unit})' : item.productName, style: GoogleFonts.inter(fontSize: 13))),
                Expanded(child: Text(item.quantity.toString().padLeft(2, '0'), textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13))),
                Expanded(flex: 2, child: Text(_formatCurrency(item.subtotal), textAlign: TextAlign.right, style: GoogleFonts.inter(fontSize: 13))),
              ],
            ),
          )),
          const Divider(thickness: 0.5, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 16),
          _buildReceiptRow('Tổng số lượng:', widget.order.items.fold<int>(0, (sum, item) => sum + item.quantity).toString(), bold: true),
          _buildReceiptRow('Tạm tính:', _formatCurrency(widget.order.totalAmount), bold: true),
          _buildReceiptRow(
            'Giảm giá:', 
            widget.order.discountType == 'percent' 
                ? '-${widget.order.discountValue}% (-${_formatCurrency(widget.order.discount)})'
                : '-${_formatCurrency(widget.order.discount)}', 
            valueColor: Colors.red,
            bold: true,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('TỔNG CỘNG:', style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w800)),
              Text(_formatCurrency(widget.order.totalAmount - widget.order.discount), style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0058A7))),
            ],
          ),
          const SizedBox(height: 8),
          _buildReceiptRow('Thanh toán:', _formatCurrency(widget.order.paidAmount), bold: true),
          if (widget.order.remainingAmount > 0)
            _buildReceiptRow('Còn nợ:', _formatCurrency(widget.order.remainingAmount), valueColor: Colors.red, bold: true),
          if ((widget.order.note ?? '').isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(thickness: 0.5, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text('Ghi chú: ${widget.order.note!}', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 24),
          Text('Cảm ơn quý khách. Hẹn gặp lại!', style: GoogleFonts.inter(fontSize: 12, fontStyle: FontStyle.italic, color: const Color(0xFF64748B))),
        ],
      ),
    );
  }

  Widget _buildReceiptRow(String label, String value, {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
              color: bold ? const Color(0xFF1E293B) : const Color(0xFF64748B),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: valueColor ?? const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF0058A7)),
        const SizedBox(width: 8),
        Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: const Color(0xFF1E293B))),
      ],
    );
  }

  Widget _buildPrinterTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildPrinterTypeTile(
            icon: Icons.receipt_long,
            label: 'In nhiệt',
            selected: _selectedPrinterType == PrinterType.thermal,
            onTap: () => setState(() => _selectedPrinterType = PrinterType.thermal),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildPrinterTypeTile(
            icon: Icons.print,
            label: 'In thường',
            selected: _selectedPrinterType == PrinterType.office,
            onTap: () => setState(() => _selectedPrinterType = PrinterType.office),
          ),
        ),
      ],
    );
  }

  Widget _buildPrinterTypeTile({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEFF6FF) : Colors.white,
          border: Border.all(color: selected ? const Color(0xFF0058A7) : const Color(0xFFE2E8F0), width: selected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? const Color(0xFF0058A7) : const Color(0xFF64748B), size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? const Color(0xFF0058A7) : const Color(0xFF1E293B),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrinterOption(
    String name,
    String status,
    IconData icon,
    PrinterMode value, {
    bool enabled = true,
  }) {
    final isSelected = _selectedMode == value && enabled;
    return GestureDetector(
      onTap: () {
        if (enabled) {
          setState(() => _selectedMode = value);
        } else {
          _openPrinterSettings();
        }
      },
      child: Opacity(
        opacity: enabled ? 1 : 0.6,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
            border: Border.all(color: isSelected ? const Color(0xFF0058A7) : const Color(0xFFE2E8F0), width: isSelected ? 1.5 : 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? const Color(0xFF0058A7) : const Color(0xFF64748B)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: isSelected ? const Color(0xFF0058A7) : const Color(0xFF1E293B))),
                    Text(status, style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B))),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: Color(0xFF0058A7), size: 20)
              else if (!enabled)
                const Icon(Icons.chevron_right, color: Color(0xFF94A3B8), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  String _btTitle() {
    final name = _config?.btDeviceName;
    if (name != null && name.trim().isNotEmpty) return 'Bluetooth: $name';
    return 'Máy in Bluetooth';
  }

  String _btStatus() {
    if (_loadingConfig) return 'Đang tải cấu hình...';
    final mac = _config?.btMacAddress;
    if (mac == null || mac.isEmpty) return 'Chưa cấu hình – nhấn để thiết lập';
    return 'MAC: $mac';
  }

  String _wifiTitle() {
    final name = _config?.wifiName;
    if (name != null && name.trim().isNotEmpty) return 'WiFi: $name';
    return 'Máy in nhiệt (WiFi/LAN)';
  }

  String _wifiStatus() {
    if (_loadingConfig) return 'Đang tải cấu hình...';
    final ip = _config?.wifiIp;
    if (ip == null || ip.isEmpty) return 'Chưa cấu hình – nhấn để thiết lập';
    return '$ip:${_config!.wifiPort}';
  }

  Future<void> _printNow() async {
    final shop = ref.read(authNotifierProvider).currentShop;
    if (shop == null) return;
    if (widget.order.id == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text('Chưa thể in: hóa đơn chưa được lưu'),
        ),
      );
      return;
    }
    if (_config == null) {
      await _openPrinterSettings();
      return;
    }
    final isOffice = _selectedPrinterType == PrinterType.office;
    if (!isOffice) {
      final hasBt = _config!.btMacAddress != null && _config!.btMacAddress!.isNotEmpty;
      final hasWifi = _config!.wifiIp != null && _config!.wifiIp!.isNotEmpty;
      if (_selectedMode == PrinterMode.bluetooth && !hasBt) {
        await _openPrinterSettings();
        return;
      }
      if (_selectedMode == PrinterMode.wifi && !hasWifi) {
        await _openPrinterSettings();
        return;
      }
    }

    final receipt = PrintReceiptFlow.buildReceiptFromOrder(
      shop: shop,
      order: widget.order,
    );

    if (!isOffice && _config!.language == PrinterLanguage.tspl) {
      await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => LabelPreviewScreen(
            receipt: receipt,
            config: _config!.copyWith(mode: _selectedMode),
            quantity: _printQuantity,
          ),
        ),
      );
      return;
    }

    final confirmed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ReceiptPreviewScreen(
          receipt: receipt,
          useCallerPrinter: true,
          confirmLabel: isOffice
              ? 'In qua máy in văn phòng'
              : (_printQuantity > 1
                  ? 'Xác nhận in $_printQuantity bản'
                  : 'Xác nhận in'),
        ),
      ),
    );
    if (confirmed != true) return;
    if (!mounted) return;

    setState(() => _printing = true);
    try {
      if (isOffice) {
        final pdfBytes = await _buildPdf(shop);
        final ok = await Printing.layoutPdf(
          onLayout: (_) async => pdfBytes,
          name: 'HoaDon_${widget.order.id}',
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: ok ? const Color(0xFF0058A7) : const Color(0xFFDC2626),
          content: Text(ok ? 'Đã gửi lệnh in tới máy in văn phòng' : 'Đã hủy in'),
        ));
      } else {
        final config = _config!.copyWith(mode: _selectedMode);
        final repo = ref.read(printerRepositoryProvider);
        var sent = 0;
        for (var i = 0; i < _printQuantity; i++) {
          final result = await repo.printReceipt(config: config, receipt: receipt);
          final ok = result.fold((_) => false, (_) => true);
          if (!ok) {
            if (!mounted) return;
            final msg = result.fold((f) => f.message, (_) => '');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              backgroundColor: const Color(0xFFDC2626),
              content: Text('In thất bại (bản ${i + 1}/$_printQuantity): $msg'),
            ));
            return;
          }
          sent++;
        }
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: const Color(0xFF0058A7),
          content: Text('Đã gửi lệnh in $sent bản'),
        ));
      }
    } finally {
      if (mounted) setState(() => _printing = false);
    }
  }

  Widget _buildOfficeOption() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        border: Border.all(color: const Color(0xFF0058A7), width: 1.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.print, color: Color(0xFF0058A7)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Máy in văn phòng',
                    style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: const Color(0xFF0058A7))),
                Text('In qua hộp thoại in của hệ điều hành',
                    style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFF64748B))),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Color(0xFF0058A7), size: 20),
        ],
      ),
    );
  }

  Future<void> _exportPdf() async {
    final shop = ref.read(authNotifierProvider).currentShop;
    try {
      final pdfBytes = await _buildPdf(shop);
      final fileName = 'HoaDon_${widget.order.id == 0 ? 'TAM' : widget.order.id}_${DateFormat('ddMMyy_HHmm').format(DateTime.now())}.pdf';
      await Printing.sharePdf(bytes: pdfBytes, filename: fileName);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thể xuất PDF: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<Uint8List> _buildPdf(Shop? shop) async {
    final doc = pw.Document();
    final shopName = (shop?.name.trim().isNotEmpty ?? false) ? shop!.name : 'KiotPro Coffee';
    final shopAddress = (shop?.address?.trim().isNotEmpty ?? false) ? shop!.address! : '';
    final shopPhone = (shop?.phone.trim().isNotEmpty ?? false) ? shop!.phone : '';
    final cashier = (shop?.ownerName.trim().isNotEmpty ?? false) ? shop!.ownerName : '—';
    final invoiceNo = InvoiceUtils.formatInvoiceNo(widget.order.id, widget.order.createdAt);
    final total = widget.order.totalAmount - widget.order.discount;

    // Load bundled Inter font with Vietnamese support
    final regularFontData = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
    final boldFontData = await rootBundle.load('assets/fonts/Inter-Bold.ttf');
    final regularFont = pw.Font.ttf(regularFontData);
    final boldFont = pw.Font.ttf(boldFontData);

    pw.TextStyle fontStyle({double fontSize = 9, bool bold = false, pw.FontStyle? fontStyle}) {
      return pw.TextStyle(
        font: bold ? boldFont : regularFont,
        fontSize: fontSize,
        fontStyle: fontStyle,
      );
    }

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80,
        margin: const pw.EdgeInsets.all(12),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              pw.Center(child: pw.Text(shopName, style: fontStyle(fontSize: 14, bold: true))),
              if (shopAddress.isNotEmpty) pw.Center(child: pw.Text(shopAddress, style: fontStyle(fontSize: 9), textAlign: pw.TextAlign.center)),
              if (shopPhone.isNotEmpty) pw.Center(child: pw.Text('Hotline: $shopPhone', style: fontStyle(fontSize: 9))),
              pw.SizedBox(height: 8),
              pw.Divider(thickness: 0.5),
              _pdfRow('Số HĐ:', invoiceNo, regularFont, boldFont),
              _pdfRow('Ngày:', DateFormat('dd/MM/yyyy HH:mm').format(widget.order.createdAt), regularFont, boldFont),
              _pdfRow('Thu ngân:', cashier, regularFont, boldFont),
              if (widget.order.customerName.isNotEmpty)
                _pdfRow('Khách:', widget.order.customerName, regularFont, boldFont),
              if (widget.order.customerPhone.isNotEmpty)
                _pdfRow('Số ĐT:', widget.order.customerPhone, regularFont, boldFont),
              pw.SizedBox(height: 6),
              pw.Divider(thickness: 0.5),
              pw.Row(children: [
                pw.Expanded(flex: 3, child: pw.Text('Món', style: fontStyle(fontSize: 10, bold: true))),
                pw.Expanded(child: pw.Text('SL', style: fontStyle(fontSize: 10, bold: true), textAlign: pw.TextAlign.center)),
                pw.Expanded(flex: 2, child: pw.Text('T.Tiền', style: fontStyle(fontSize: 10, bold: true), textAlign: pw.TextAlign.right)),
              ]),
              pw.Divider(thickness: 0.5),
              ...widget.order.items.map((item) => pw.Padding(
                    padding: const pw.EdgeInsets.symmetric(vertical: 2),
                    child: pw.Row(children: [
                      pw.Expanded(flex: 3, child: pw.Text(item.unit != null && item.unit!.isNotEmpty ? '${item.productName} (${item.unit})' : item.productName, style: fontStyle(fontSize: 10))),
                      pw.Expanded(child: pw.Text(item.quantity.toString(), style: fontStyle(fontSize: 10), textAlign: pw.TextAlign.center)),
                      pw.Expanded(flex: 2, child: pw.Text(_formatCurrency(item.subtotal), style: fontStyle(fontSize: 10), textAlign: pw.TextAlign.right)),
                    ]),
                  )),
              pw.Divider(thickness: 0.5),
              _pdfRow('Tổng số lượng:', widget.order.items.fold<int>(0, (sum, item) => sum + item.quantity).toString(), regularFont, boldFont, bold: true),
              _pdfRow('Tạm tính:', _formatCurrency(widget.order.totalAmount), regularFont, boldFont, bold: true),
              if (widget.order.discount > 0)
                _pdfRow(
                  'Giảm giá:',
                  widget.order.discountType == 'percent'
                      ? '-${widget.order.discountValue}% (-${_formatCurrency(widget.order.discount)})'
                      : '-${_formatCurrency(widget.order.discount)}',
                  regularFont,
                  boldFont,
                  bold: true,
                ),
              pw.SizedBox(height: 4),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TỔNG CỘNG:', style: fontStyle(fontSize: 12, bold: true)),
                  pw.Text(_formatCurrency(total), style: fontStyle(fontSize: 12, bold: true)),
                ],
              ),
              pw.SizedBox(height: 4),
              _pdfRow('Thanh toán:', _formatCurrency(widget.order.paidAmount), regularFont, boldFont, bold: true),
              if (widget.order.remainingAmount > 0)
                _pdfRow('Còn nợ:', _formatCurrency(widget.order.remainingAmount), regularFont, boldFont, bold: true),
              if ((widget.order.note ?? '').isNotEmpty) ...[
                pw.SizedBox(height: 8),
                pw.Divider(thickness: 0.5),
                pw.SizedBox(height: 4),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1),
                  child: pw.Text('Ghi chú: ${widget.order.note!}', style: pw.TextStyle(font: boldFont, fontSize: 9)),
                ),
                pw.SizedBox(height: 4),
              ],
              pw.SizedBox(height: 12),
              pw.Center(child: pw.Text('Cảm ơn quý khách. Hẹn gặp lại!', style: fontStyle(fontSize: 9, fontStyle: pw.FontStyle.italic))),
            ],
          );
        },
      ),
    );
    return doc.save();
  }

  pw.Widget _pdfRow(String label, String value, pw.Font regularFont, pw.Font boldFont, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: bold ? boldFont : regularFont, fontSize: 9)),
          pw.Text(value, style: pw.TextStyle(font: boldFont, fontSize: 9)),
        ],
      ),
    );
  }

  Widget _buildBottomNavAction(IconData icon, String label, bool isActive, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: isActive ? const Color(0xFF0058A7) : const Color(0xFF94A3B8), size: 22),
            const SizedBox(height: 4),
            Text(label, style: GoogleFonts.inter(fontSize: 10, fontWeight: isActive ? FontWeight.w700 : FontWeight.w500, color: isActive ? const Color(0xFF0058A7) : const Color(0xFF94A3B8))),
          ],
        ),
      ),
    );
  }
}
