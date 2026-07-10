import 'package:kiotpro_pos/core/failures/failure.dart';

class PrinterFailure extends Failure {
  const PrinterFailure(super.message, [super.error]);
}

class PrinterOfflineFailure extends PrinterFailure {
  const PrinterOfflineFailure([String? msg])
      : super(msg ?? 'Máy in đang ngoại tuyến');
}

class BluetoothDisabledFailure extends PrinterFailure {
  const BluetoothDisabledFailure([String? msg])
      : super(msg ?? 'Bluetooth chưa được bật');
}

class PrinterPermissionFailure extends PrinterFailure {
  const PrinterPermissionFailure([String? msg])
      : super(msg ?? 'Thiếu quyền truy cập Bluetooth');
}

class InvalidIpFailure extends PrinterFailure {
  const InvalidIpFailure([String? msg])
      : super(msg ?? 'Địa chỉ IP không hợp lệ');
}

class SocketTimeoutFailure extends PrinterFailure {
  const SocketTimeoutFailure([String? msg])
      : super(msg ?? 'Hết thời gian kết nối tới máy in');
}

class PrinterNotFoundFailure extends PrinterFailure {
  const PrinterNotFoundFailure([String? msg])
      : super(msg ?? 'Không tìm thấy máy in');
}

class PrinterConfigNotFoundFailure extends PrinterFailure {
  const PrinterConfigNotFoundFailure([String? msg])
      : super(msg ?? 'Chưa cấu hình máy in');
}
