import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';

part 'printer_settings_state.freezed.dart';

@freezed
class PrinterSettingsState with _$PrinterSettingsState {
  const factory PrinterSettingsState({
    @Default(PrinterType.thermal) PrinterType type,
    @Default(PrinterLanguage.escPos) PrinterLanguage language,
    @Default(TsplMediaType.continuous) TsplMediaType tsplMedia,
    @Default(3.0) double tsplGapMm,
    @Default(40.0) double tsplLabelHeightMm,
    @Default(PrinterMode.bluetooth) PrinterMode mode,
    @Default(PrinterPaperSize.mm58) PrinterPaperSize paperSize,
    String? btDeviceName,
    String? btMacAddress,
    String? wifiName,
    @Default('') String wifiIp,
    @Default(9100) int wifiPort,
    @Default(false) bool isLoading,
    @Default(false) bool isSaving,
    @Default(false) bool isTesting,
    @Default(<BluetoothDeviceInfo>[]) List<BluetoothDeviceInfo> pairedDevices,
    @Default(false) bool scanningBluetooth,
    @Default(true) bool useVietnamese,
    int? configId,
    String? errorMessage,
    String? infoMessage,
  }) = _PrinterSettingsState;
}
