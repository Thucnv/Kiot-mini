import 'package:freezed_annotation/freezed_annotation.dart';

part 'printer_config.freezed.dart';
part 'printer_config.g.dart';

enum PrinterMode { bluetooth, wifi }

enum PrinterPaperSize { mm58, mm80, a5, a6, a7, a8 }

/// thermal: ESC/POS thermal printer (58/80mm) via Bluetooth or raw TCP.
/// office: Standard office printer (laser/inkjet) via the system print
///         dialog using a rendered PDF. Connection mode is not used.
enum PrinterType { thermal, office }

/// Command language the thermal printer understands.
/// escPos: receipt printers (most 58/80mm ESC/POS printers).
/// tspl: TSC/TSPL label printers (e.g. Xprinter XP-420B).
enum PrinterLanguage { escPos, tspl }

/// Media type for TSPL label printers.
/// continuous: one long roll, bill length is variable.
/// gap: die-cut labels with a gap between each label (fixed size).
enum TsplMediaType { continuous, gap }

/// Print orientation for TSPL label media. Maps to the TSPL `DIRECTION`
/// and `MIRROR` commands so the user can rotate / flip the printed content
/// to match how the label is fed into the printer.
enum LabelDirection { normal, rotate180, mirror, mirror180 }

extension LabelDirectionX on LabelDirection {
  /// TSPL `DIRECTION` value (0 = top-down, 1 = bottom-up).
  int get tsplDirection =>
      this == LabelDirection.rotate180 || this == LabelDirection.mirror180
          ? 1
          : 0;

  /// TSPL `MIRROR` value (0 = normal, 1 = horizontally mirrored).
  int get tsplMirror =>
      this == LabelDirection.mirror || this == LabelDirection.mirror180 ? 1 : 0;

  /// Quarter turns applied to the on-screen preview so it matches the
  /// printed orientation.
  int get previewQuarterTurns =>
      this == LabelDirection.rotate180 || this == LabelDirection.mirror180
          ? 2
          : 0;

  String get value {
    switch (this) {
      case LabelDirection.normal:
        return 'normal';
      case LabelDirection.rotate180:
        return 'rotate180';
      case LabelDirection.mirror:
        return 'mirror';
      case LabelDirection.mirror180:
        return 'mirror180';
    }
  }

  static LabelDirection fromString(String? v) {
    switch (v) {
      case 'rotate180':
        return LabelDirection.rotate180;
      case 'mirror':
        return LabelDirection.mirror;
      case 'mirror180':
        return LabelDirection.mirror180;
      default:
        return LabelDirection.normal;
    }
  }
}

extension PrinterModeX on PrinterMode {
  String get value => this == PrinterMode.bluetooth ? 'bluetooth' : 'wifi';
  static PrinterMode fromString(String? v) =>
      v == 'wifi' ? PrinterMode.wifi : PrinterMode.bluetooth;
}

extension PrinterPaperSizeX on PrinterPaperSize {
  String get value {
    switch (this) {
      case PrinterPaperSize.mm58:
        return '58';
      case PrinterPaperSize.mm80:
        return '80';
      case PrinterPaperSize.a5:
        return 'a5';
      case PrinterPaperSize.a6:
        return 'a6';
      case PrinterPaperSize.a7:
        return 'a7';
      case PrinterPaperSize.a8:
        return 'a8';
    }
  }

  int get widthMm {
    switch (this) {
      case PrinterPaperSize.mm58:
        return 58;
      case PrinterPaperSize.mm80:
        return 80;
      case PrinterPaperSize.a5:
        return 148;
      case PrinterPaperSize.a6:
        return 105;
      case PrinterPaperSize.a7:
        return 74;
      case PrinterPaperSize.a8:
        return 52;
    }
  }

  int get heightMm {
    switch (this) {
      case PrinterPaperSize.mm58:
        return 0;
      case PrinterPaperSize.mm80:
        return 0;
      case PrinterPaperSize.a5:
        return 210;
      case PrinterPaperSize.a6:
        return 148;
      case PrinterPaperSize.a7:
        return 105;
      case PrinterPaperSize.a8:
        return 74;
    }
  }

  String get label {
    switch (this) {
      case PrinterPaperSize.mm58:
        return '58mm';
      case PrinterPaperSize.mm80:
        return '80mm';
      case PrinterPaperSize.a5:
        return 'A5';
      case PrinterPaperSize.a6:
        return 'A6';
      case PrinterPaperSize.a7:
        return 'A7';
      case PrinterPaperSize.a8:
        return 'A8';
    }
  }

  static PrinterPaperSize fromString(String? v) {
    switch (v) {
      case '80':
        return PrinterPaperSize.mm80;
      case 'a5':
        return PrinterPaperSize.a5;
      case 'a6':
        return PrinterPaperSize.a6;
      case 'a7':
        return PrinterPaperSize.a7;
      case 'a8':
        return PrinterPaperSize.a8;
      default:
        return PrinterPaperSize.mm58;
    }
  }
}

extension PrinterTypeX on PrinterType {
  String get value => this == PrinterType.office ? 'office' : 'thermal';
  static PrinterType fromString(String? v) =>
      v == 'office' ? PrinterType.office : PrinterType.thermal;
}

extension PrinterLanguageX on PrinterLanguage {
  String get value => this == PrinterLanguage.tspl ? 'tspl' : 'escpos';
  static PrinterLanguage fromString(String? v) =>
      v == 'tspl' ? PrinterLanguage.tspl : PrinterLanguage.escPos;
}

extension TsplMediaTypeX on TsplMediaType {
  String get value => this == TsplMediaType.gap ? 'gap' : 'continuous';
  static TsplMediaType fromString(String? v) =>
      v == 'gap' ? TsplMediaType.gap : TsplMediaType.continuous;
}

@freezed
class PrinterConfig with _$PrinterConfig {
  const factory PrinterConfig({
    required int id,
    required int shopId,
    @Default(PrinterType.thermal) PrinterType type,
    @Default(PrinterLanguage.escPos) PrinterLanguage language,
    @Default(TsplMediaType.continuous) TsplMediaType tsplMedia,
    @Default(3.0) double tsplGapMm,
    @Default(40.0) double tsplLabelHeightMm,
    required PrinterMode mode,
    required PrinterPaperSize paperSize,
    String? btDeviceName,
    String? btMacAddress,
    String? wifiName,
    String? wifiIp,
    @Default(9100) int wifiPort,
    @Default(true) bool useVietnamese,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _PrinterConfig;

  factory PrinterConfig.fromJson(Map<String, dynamic> json) =>
      _$PrinterConfigFromJson(json);
}

/// Lightweight representation of a discoverable Bluetooth device.
@freezed
class BluetoothDeviceInfo with _$BluetoothDeviceInfo {
  const factory BluetoothDeviceInfo({
    required String name,
    required String macAddress,
  }) = _BluetoothDeviceInfo;

  factory BluetoothDeviceInfo.fromJson(Map<String, dynamic> json) =>
      _$BluetoothDeviceInfoFromJson(json);
}
