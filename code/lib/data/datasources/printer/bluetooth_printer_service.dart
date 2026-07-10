import 'package:kiotpro_pos/core/failures/printer_failure.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

/// Wraps the `print_bluetooth_thermal` plugin behind a thin domain
/// surface so that the rest of the app stays decoupled from the
/// vendor SDK and we can throw rich [PrinterFailure] subclasses.
class BluetoothPrinterService {
  const BluetoothPrinterService();

  Future<bool> isBluetoothEnabled() async {
    try {
      return await PrintBluetoothThermal.bluetoothEnabled;
    } catch (e) {
      throw BluetoothDisabledFailure(e.toString());
    }
  }

  Future<List<BluetoothDeviceInfo>> getPairedDevices() async {
    try {
      if (!await PrintBluetoothThermal.bluetoothEnabled) {
        throw const BluetoothDisabledFailure();
      }
      final devices = await PrintBluetoothThermal.pairedBluetooths;
      return devices
          .map((d) => BluetoothDeviceInfo(name: d.name, macAddress: d.macAdress))
          .toList(growable: false);
    } on PrinterFailure {
      rethrow;
    } catch (e) {
      // Most often a missing BLUETOOTH_CONNECT permission on Android 12+.
      throw PrinterPermissionFailure(e.toString());
    }
  }

  Future<void> connect(String macAddress) async {
    if (macAddress.isEmpty) {
      throw const PrinterNotFoundFailure('Chưa chọn máy in Bluetooth');
    }
    try {
      if (!await PrintBluetoothThermal.bluetoothEnabled) {
        throw const BluetoothDisabledFailure();
      }
      final ok = await PrintBluetoothThermal.connect(macPrinterAddress: macAddress);
      if (!ok) {
        throw const PrinterOfflineFailure('Không thể kết nối tới máy in Bluetooth');
      }
    } on PrinterFailure {
      rethrow;
    } catch (e) {
      throw PrinterOfflineFailure(e.toString());
    }
  }

  Future<bool> isConnected() async {
    try {
      return await PrintBluetoothThermal.connectionStatus;
    } catch (_) {
      return false;
    }
  }

  Future<void> disconnect() async {
    try {
      await PrintBluetoothThermal.disconnect;
    } catch (_) {
      // best-effort
    }
  }

  Future<void> sendBytes(List<int> bytes) async {
    try {
      final ok = await PrintBluetoothThermal.writeBytes(bytes);
      if (!ok) {
        throw const PrinterOfflineFailure('Không gửi được dữ liệu in qua Bluetooth');
      }
    } on PrinterFailure {
      rethrow;
    } catch (e) {
      throw PrinterOfflineFailure(e.toString());
    }
  }

  /// High-level helper used for "Test Connection" and "Print Test".
  /// Connects, sends bytes (optional), then disconnects.
  Future<void> sendOneShot(String macAddress, {List<int>? bytes}) async {
    await connect(macAddress);
    try {
      if (bytes != null) {
        await sendBytes(bytes);
      }
    } finally {
      await disconnect();
    }
  }
}
