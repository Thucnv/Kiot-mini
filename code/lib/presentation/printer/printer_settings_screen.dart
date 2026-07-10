import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_notifier.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_state.dart';

class PrinterSettingsScreen extends ConsumerStatefulWidget {
  const PrinterSettingsScreen({super.key});

  @override
  ConsumerState<PrinterSettingsScreen> createState() =>
      _PrinterSettingsScreenState();
}

class _PrinterSettingsScreenState extends ConsumerState<PrinterSettingsScreen> {
  static const _primary = Color(0xFF0070D2);
  static const _header = Color(0xFF0058A7);
  static const _neutral = Color(0xFF475569);
  static const _danger = Color(0xFFDC2626);

  late final TextEditingController _ipController;
  late final TextEditingController _portController;
  late final TextEditingController _wifiNameController;
  late final TextEditingController _gapController;
  late final TextEditingController _labelHeightController;

  int? _shopId;
  PrinterSettingsState? _lastSyncedState;

  @override
  void initState() {
    super.initState();
    _ipController = TextEditingController();
    _portController = TextEditingController(text: '9100');
    _wifiNameController = TextEditingController();
    _gapController = TextEditingController(text: '3');
    _labelHeightController = TextEditingController(text: '40');
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _wifiNameController.dispose();
    _gapController.dispose();
    _labelHeightController.dispose();
    super.dispose();
  }

  void _syncControllers(PrinterSettingsState state) {
    if (_lastSyncedState == state) return;
    if (_ipController.text != state.wifiIp) {
      _ipController.text = state.wifiIp;
      _ipController.selection =
          TextSelection.collapsed(offset: _ipController.text.length);
    }
    final portText = state.wifiPort.toString();
    if (_portController.text != portText) {
      _portController.text = portText;
    }
    final name = state.wifiName ?? '';
    if (_wifiNameController.text != name) {
      _wifiNameController.text = name;
    }
    final gapText = _trimNum(state.tsplGapMm);
    if (_gapController.text != gapText) {
      _gapController.text = gapText;
    }
    final heightText = _trimNum(state.tsplLabelHeightMm);
    if (_labelHeightController.text != heightText) {
      _labelHeightController.text = heightText;
    }
    _lastSyncedState = state;
  }

  String _trimNum(double v) =>
      v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

  void _showMessages(PrinterSettingsState state) {
    if (state.errorMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            backgroundColor: _danger,
            content: Text(state.errorMessage!),
          ));
        ref
            .read(printerSettingsNotifierProvider(_shopId!).notifier)
            .clearMessages();
      });
    } else if (state.infoMessage != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            backgroundColor: _primary,
            content: Text(state.infoMessage!),
          ));
        ref
            .read(printerSettingsNotifierProvider(_shopId!).notifier)
            .clearMessages();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(authNotifierProvider).currentShop;
    if (shop == null) {
      return const Scaffold(
        body: Center(child: Text('Vui lòng đăng nhập')),
      );
    }
    _shopId = shop.id;
    final state = ref.watch(printerSettingsNotifierProvider(shop.id));
    final notifier = ref.read(printerSettingsNotifierProvider(shop.id).notifier);

    _syncControllers(state);
    _showMessages(state);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: _header),
        title: Text(
          'Cấu hình máy in',
          style: GoogleFonts.inter(
            color: _header,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _typeSelector(state, notifier),
                        const SizedBox(height: 16),
                        _modeSelector(state, notifier),
                        const SizedBox(height: 16),
                        _languageSelector(state, notifier),
                        const SizedBox(height: 16),
                        _vietnameseToggle(state, notifier),
                        const SizedBox(height: 16),
                        if (state.language == PrinterLanguage.tspl) ...[
                          _tsplMediaPanel(state, notifier),
                          const SizedBox(height: 16),
                        ] else ...[
                          _paperSizeSelector(state, notifier),
                          const SizedBox(height: 16),
                        ],
                        if (state.mode == PrinterMode.bluetooth)
                          _bluetoothPanel(state, notifier)
                        else
                          _wifiPanel(state, notifier),
                        const SizedBox(height: 24),
                        _actionButtons(state, notifier),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  Widget _card({required Widget child}) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: child,
      );

  Widget _sectionTitle(String text) => Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: _header,
        ),
      );

  Widget _typeSelector(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Loại máy in'),
          const SizedBox(height: 12),
          _modeTile(
            icon: Icons.receipt_long,
            label: 'In nhiệt ESC/POS',
            selected: s.type == PrinterType.thermal,
            onTap: () => n.setType(PrinterType.thermal),
          ),
          const SizedBox(height: 8),
          Text(
            'Máy in nhiệt ESC/POS (58/80mm) qua Bluetooth hoặc WiFi.',
            style: GoogleFonts.inter(fontSize: 12, color: _neutral),
          ),
        ],
      ),
    );
  }

  Widget _modeSelector(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Loại kết nối'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _modeTile(
                  icon: Icons.bluetooth,
                  label: 'Bluetooth',
                  selected: s.mode == PrinterMode.bluetooth,
                  onTap: () => n.setMode(PrinterMode.bluetooth),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _modeTile(
                  icon: Icons.wifi,
                  label: 'WiFi (LAN)',
                  selected: s.mode == PrinterMode.wifi,
                  onTap: () => n.setMode(PrinterMode.wifi),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _modeTile({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? _primary.withOpacity(0.08) : Colors.white,
          border: Border.all(
              color: selected ? _primary : const Color(0xFFE2E8F0),
              width: selected ? 1.5 : 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? _primary : _neutral),
            const SizedBox(width: 8),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: selected ? _primary : _neutral,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageSelector(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Ngôn ngữ lệnh in'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _modeTile(
                  icon: Icons.receipt_long,
                  label: 'ESC/POS',
                  selected: s.language == PrinterLanguage.escPos,
                  onTap: () => n.setLanguage(PrinterLanguage.escPos),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _modeTile(
                  icon: Icons.qr_code_2,
                  label: 'TSPL (nhãn)',
                  selected: s.language == PrinterLanguage.tspl,
                  onTap: () => n.setLanguage(PrinterLanguage.tspl),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            s.language == PrinterLanguage.tspl
                ? 'Dùng cho máy in tem nhãn TSC/TSPL (vd: Xprinter XP-420B). Khổ giấy chọn ở trên dùng làm chiều rộng, hóa đơn in trên giấy liên tục.'
                : 'Dùng cho máy in hóa đơn nhiệt ESC/POS thông thường (58/80mm).',
            style: GoogleFonts.inter(fontSize: 12, color: _neutral),
          ),
        ],
      ),
    );
  }

  Widget _vietnameseToggle(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle('In có dấu tiếng Việt'),
                const SizedBox(height: 4),
                Text(
                  s.useVietnamese
                      ? 'In đầy đủ dấu tiếng Việt (UTF-8). Yêu cầu máy in hỗ trợ.'
                      : 'Bỏ dấu khi in (ASCII). Tương thích mọi máy in nhiệt.',
                  style: GoogleFonts.inter(fontSize: 12, color: _neutral),
                ),
              ],
            ),
          ),
          Switch(
            value: s.useVietnamese,
            activeColor: _primary,
            onChanged: (v) => n.setUseVietnamese(v),
          ),
        ],
      ),
    );
  }

  Widget _tsplMediaPanel(PrinterSettingsState s, PrinterSettingsNotifier n) {
    final isGap = s.tsplMedia == TsplMediaType.gap;
    final tsplSizes = [
      PrinterPaperSize.a5,
      PrinterPaperSize.a6,
      PrinterPaperSize.a7,
      PrinterPaperSize.a8,
    ];
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Cài đặt giấy (TSPL)'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _modeTile(
                  icon: Icons.receipt_long,
                  label: 'Giấy liền',
                  selected: !isGap,
                  onTap: () => n.setTsplMedia(TsplMediaType.continuous),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _modeTile(
                  icon: Icons.view_agenda,
                  label: 'Decal (có khe)',
                  selected: isGap,
                  onTap: () => n.setTsplMedia(TsplMediaType.gap),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _sectionTitle('Khổ giấy'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final size in tsplSizes) ...[
                Expanded(
                  child: _modeTile(
                    icon: Icons.description,
                    label: size.label,
                    selected: s.paperSize == size,
                    onTap: () => n.setPaperSize(size),
                  ),
                ),
                if (size != tsplSizes.last)
                  const SizedBox(width: 12),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${s.paperSize.widthMm} x ${s.paperSize.heightMm} mm',
            style: GoogleFonts.inter(fontSize: 12, color: _neutral),
          ),
          if (isGap) ...[
            const SizedBox(height: 16),
            _textField(
              controller: _gapController,
              label: 'Khe hở (mm)',
              hint: '3',
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (v) => n.setTsplGapMm(double.tryParse(v) ?? 3),
            ),
          ],
        ],
      ),
    );
  }

  Widget _paperSizeSelector(PrinterSettingsState s, PrinterSettingsNotifier n) {
    final thermalSizes = [
      PrinterPaperSize.mm58,
      PrinterPaperSize.mm80,
    ];
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Khổ giấy'),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final size in thermalSizes) ...[
                Expanded(
                  child: _modeTile(
                    icon: Icons.receipt_long,
                    label: size.label,
                    selected: s.paperSize == size,
                    onTap: () => n.setPaperSize(size),
                  ),
                ),
                if (size != thermalSizes.last)
                  const SizedBox(width: 12),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _bluetoothPanel(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _sectionTitle('Máy in Bluetooth'),
              const Spacer(),
              TextButton.icon(
                onPressed: s.scanningBluetooth ? null : n.scanBluetoothDevices,
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(s.scanningBluetooth ? 'Đang quét...' : 'Quét lại'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (s.btDeviceName != null && s.btMacAddress != null)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bluetooth_connected, color: _primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(s.btDeviceName!,
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600)),
                        Text(s.btMacAddress!,
                            style: GoogleFonts.inter(
                                fontSize: 12, color: _neutral)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          if (s.pairedDevices.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Chưa có thiết bị nào. Nhấn "Quét lại" để tải danh sách máy in đã ghép đôi.',
                style: GoogleFonts.inter(color: _neutral),
              ),
            )
          else
            ...s.pairedDevices.map(
              (d) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.print, color: _primary),
                title: Text(d.name,
                    style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                subtitle: Text(d.macAddress,
                    style: GoogleFonts.inter(fontSize: 12, color: _neutral)),
                trailing: s.btMacAddress == d.macAddress
                    ? const Icon(Icons.check_circle, color: _primary)
                    : const Icon(Icons.radio_button_unchecked,
                        color: Color(0xFFCBD5E1)),
                onTap: () => n.selectBluetoothDevice(d),
              ),
            ),
        ],
      ),
    );
  }

  Widget _wifiPanel(PrinterSettingsState s, PrinterSettingsNotifier n) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Máy in WiFi (TCP)'),
          const SizedBox(height: 12),
          _textField(
            controller: _wifiNameController,
            label: 'Tên máy in',
            hint: 'Ví dụ: Bếp 1',
            onChanged: n.setWifiName,
            capitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 12),
          _textField(
            controller: _ipController,
            label: 'Địa chỉ IP',
            hint: '192.168.1.100',
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            onChanged: n.setWifiIp,
          ),
          const SizedBox(height: 12),
          _textField(
            controller: _portController,
            label: 'Cổng (Port)',
            hint: '9100',
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => n.setWifiPort(int.tryParse(v) ?? 9100),
          ),
        ],
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    String? hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    TextCapitalization capitalization = TextCapitalization.none,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                fontSize: 13, fontWeight: FontWeight.w600, color: _neutral)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          textCapitalization: capitalization,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFFE2E8F0))),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Color(0xFFE2E8F0))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: _primary, width: 1.5)),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Widget _actionButtons(PrinterSettingsState s, PrinterSettingsNotifier n) {
    final busy = s.isSaving || s.isTesting;

    final outlinedStyle = OutlinedButton.styleFrom(
      foregroundColor: _primary,
      side: const BorderSide(color: _primary),
      padding: const EdgeInsets.symmetric(vertical: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : n.testConnection,
                icon: const Icon(Icons.link),
                label: const Text('Test kết nối'),
                style: outlinedStyle,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: busy ? null : n.printTest,
                icon: const Icon(Icons.print),
                label: const Text('In thử'),
                style: outlinedStyle,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: busy ? null : () => n.save(),
          icon: s.isSaving
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
              : const Icon(Icons.save),
          label: const Text('Lưu cấu hình'),
          style: ElevatedButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
          ),
        ),
      ],
    );
  }
}
