import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/domain/entities/tspl_label_options.dart';

abstract class PrinterRepository {
  Future<Either<Failure, PrinterConfig?>> getConfig(int shopId);

  Future<Either<Failure, PrinterConfig>> saveConfig(PrinterConfig config);

  Future<Either<Failure, List<BluetoothDeviceInfo>>> scanPairedBluetoothDevices();

  Future<Either<Failure, Unit>> testConnection(PrinterConfig config);

  Future<Either<Failure, Unit>> printTest(PrinterConfig config);

  Future<Either<Failure, Unit>> printReceipt({
    required PrinterConfig config,
    required Receipt receipt,
  });

  /// Prints [receipt] as a fixed-size TSPL label using the editable
  /// [options] (paper size in inches, orientation and print density).
  Future<Either<Failure, Unit>> printLabel({
    required PrinterConfig config,
    required Receipt receipt,
    required TsplLabelOptions options,
  });
}
