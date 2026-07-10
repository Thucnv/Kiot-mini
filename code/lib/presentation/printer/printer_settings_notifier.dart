import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/di/printer_providers.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/repositories/printer_repository.dart';
import 'package:kiotpro_pos/presentation/printer/printer_settings_state.dart';

class PrinterSettingsNotifier extends StateNotifier<PrinterSettingsState> {
  PrinterSettingsNotifier(this._repository, this._shopId)
      : super(const PrinterSettingsState());

  final PrinterRepository _repository;
  final int _shopId;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, errorMessage: null, infoMessage: null);
    final result = await _repository.getConfig(_shopId);
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (config) {
        if (config == null) {
          state = state.copyWith(isLoading: false);
        } else {
          state = state.copyWith(
            isLoading: false,
            configId: config.id,
            type: config.type,
            language: config.language,
            tsplMedia: config.tsplMedia,
            tsplGapMm: config.tsplGapMm,
            tsplLabelHeightMm: config.tsplLabelHeightMm,
            mode: config.mode,
            paperSize: config.paperSize,
            btDeviceName: config.btDeviceName,
            btMacAddress: config.btMacAddress,
            wifiName: config.wifiName,
            wifiIp: config.wifiIp ?? '',
            wifiPort: config.wifiPort,
            useVietnamese: config.useVietnamese,
          );
        }
      },
    );
  }

  void setType(PrinterType type) =>
      state = state.copyWith(type: type, errorMessage: null, infoMessage: null);

  void setLanguage(PrinterLanguage language) => state =
      state.copyWith(language: language, errorMessage: null, infoMessage: null);

  void setTsplMedia(TsplMediaType media) =>
      state = state.copyWith(tsplMedia: media);

  void setTsplGapMm(double value) => state = state.copyWith(tsplGapMm: value);

  void setTsplLabelHeightMm(double value) =>
      state = state.copyWith(tsplLabelHeightMm: value);

  void setMode(PrinterMode mode) =>
      state = state.copyWith(mode: mode, errorMessage: null, infoMessage: null);

  void setPaperSize(PrinterPaperSize size) =>
      state = state.copyWith(paperSize: size);

  void setWifiName(String value) => state = state.copyWith(wifiName: value);
  void setWifiIp(String value) => state = state.copyWith(wifiIp: value.trim());
  void setWifiPort(int value) => state = state.copyWith(wifiPort: value);
  void setUseVietnamese(bool value) => state = state.copyWith(useVietnamese: value);

  Future<void> scanBluetoothDevices() async {
    state = state.copyWith(scanningBluetooth: true, errorMessage: null);
    final result = await _repository.scanPairedBluetoothDevices();
    result.fold(
      (failure) => state = state.copyWith(
        scanningBluetooth: false,
        errorMessage: failure.message,
      ),
      (list) => state = state.copyWith(
        scanningBluetooth: false,
        pairedDevices: list,
      ),
    );
  }

  void selectBluetoothDevice(BluetoothDeviceInfo device) {
    state = state.copyWith(
      btDeviceName: device.name,
      btMacAddress: device.macAddress,
    );
  }

  PrinterConfig _buildConfig() {
    final now = DateTime.now();
    return PrinterConfig(
      id: state.configId ?? 0,
      shopId: _shopId,
      type: state.type,
      language: state.language,
      tsplMedia: state.tsplMedia,
      tsplGapMm: state.tsplGapMm,
      tsplLabelHeightMm: state.tsplLabelHeightMm,
      mode: state.mode,
      paperSize: state.paperSize,
      btDeviceName: state.btDeviceName,
      btMacAddress: state.btMacAddress,
      wifiName: state.wifiName,
      wifiIp: state.wifiIp.isEmpty ? null : state.wifiIp,
      wifiPort: state.wifiPort,
      useVietnamese: state.useVietnamese,
      createdAt: now,
      updatedAt: now,
    );
  }

  Future<bool> save() async {
    state = state.copyWith(isSaving: true, errorMessage: null, infoMessage: null);
    final result = await _repository.saveConfig(_buildConfig());
    return result.fold(
      (failure) {
        state = state.copyWith(isSaving: false, errorMessage: failure.message);
        return false;
      },
      (config) {
        state = state.copyWith(
          isSaving: false,
          configId: config.id,
          infoMessage: 'Đã lưu cấu hình máy in',
        );
        return true;
      },
    );
  }

  Future<void> testConnection() async {
    state = state.copyWith(isTesting: true, errorMessage: null, infoMessage: null);
    final result = await _repository.testConnection(_buildConfig());
    state = result.fold(
      (failure) => state.copyWith(
        isTesting: false,
        errorMessage: 'Không thể kết nối máy in: ${failure.message}',
      ),
      (_) => state.copyWith(
        isTesting: false,
        infoMessage: 'Máy in đã kết nối thành công',
      ),
    );
  }

  Future<void> printTest() async {
    state = state.copyWith(isTesting: true, errorMessage: null, infoMessage: null);
    final result = await _repository.printTest(_buildConfig());
    state = result.fold(
      (failure) => state.copyWith(
        isTesting: false,
        errorMessage: 'In thử thất bại: ${failure.message}',
      ),
      (_) => state.copyWith(
        isTesting: false,
        infoMessage: 'Đã gửi lệnh in thử',
      ),
    );
  }

  void clearMessages() =>
      state = state.copyWith(errorMessage: null, infoMessage: null);
}

final printerSettingsNotifierProvider = StateNotifierProvider.autoDispose
    .family<PrinterSettingsNotifier, PrinterSettingsState, int>((ref, shopId) {
  final repo = ref.watch(printerRepositoryProvider);
  final notifier = PrinterSettingsNotifier(repo, shopId);
  notifier.load();
  return notifier;
});
