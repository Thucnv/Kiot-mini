import 'dart:async';
import 'dart:io';

import 'package:kiotpro_pos/core/failures/printer_failure.dart';

/// Sends ESC/POS bytes to a network thermal printer over a raw TCP
/// socket (RAW/JetDirect, default port 9100).
class WifiPrinterService {
  const WifiPrinterService({this.connectTimeout = const Duration(seconds: 5)});

  final Duration connectTimeout;

  static final RegExp _ipv4Pattern = RegExp(
    r'^((25[0-5]|2[0-4]\d|1?\d?\d)\.){3}(25[0-5]|2[0-4]\d|1?\d?\d)$',
  );

  bool isValidIp(String ip) => _ipv4Pattern.hasMatch(ip.trim());

  void _validate(String ip, int port) {
    if (!isValidIp(ip)) {
      throw const InvalidIpFailure();
    }
    if (port <= 0 || port > 65535) {
      throw const InvalidIpFailure('Cổng không hợp lệ');
    }
  }

  /// Opens a socket and immediately closes it. Used for "Test Connection".
  Future<void> testConnection(String ip, int port) async {
    _validate(ip, port);
    Socket? socket;
    try {
      socket = await Socket.connect(ip.trim(), port, timeout: connectTimeout);
    } on SocketException catch (e) {
      throw PrinterOfflineFailure(e.message);
    } on TimeoutException {
      throw const SocketTimeoutFailure();
    } catch (e) {
      throw PrinterOfflineFailure(e.toString());
    } finally {
      await socket?.flush().catchError((_) {});
      socket?.destroy();
    }
  }

  Future<void> sendBytes({
    required String ip,
    required int port,
    required List<int> bytes,
  }) async {
    _validate(ip, port);
    Socket? socket;
    try {
      socket = await Socket.connect(ip.trim(), port, timeout: connectTimeout);
      // Disable Nagle so the bytes are pushed to the printer immediately.
      socket.setOption(SocketOption.tcpNoDelay, true);
      socket.add(bytes);
      await socket.flush();
      // Give the printer time to process and print the data.
      await Future<void>.delayed(const Duration(milliseconds: 1000));
      // Gracefully half-close (sends FIN) so the OS drains the send buffer
      // and the printer receives every byte before the socket is torn down.
      await socket.close();
    } on SocketException catch (e) {
      throw PrinterOfflineFailure(e.message);
    } on TimeoutException {
      throw const SocketTimeoutFailure();
    } catch (e) {
      throw PrinterOfflineFailure(e.toString());
    } finally {
      socket?.destroy();
    }
  }
}
