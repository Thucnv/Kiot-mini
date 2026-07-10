import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/failures/printer_failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart' hide PrinterConfig;
import 'package:kiotpro_pos/data/datasources/local/database.dart' as db show PrinterConfig;
import 'package:kiotpro_pos/data/datasources/printer/bluetooth_printer_service.dart';
import 'package:kiotpro_pos/data/datasources/printer/receipt_builder.dart';
import 'package:kiotpro_pos/data/datasources/printer/tspl_receipt_builder.dart';
import 'package:kiotpro_pos/data/datasources/printer/wifi_printer_service.dart';
import 'package:kiotpro_pos/domain/entities/printer_config.dart';
import 'package:kiotpro_pos/domain/entities/receipt.dart';
import 'package:kiotpro_pos/domain/entities/tspl_label_options.dart';
import 'package:kiotpro_pos/domain/repositories/printer_repository.dart';

class PrinterRepositoryImpl implements PrinterRepository {
  PrinterRepositoryImpl({
    required AppDatabase database,
    required BluetoothPrinterService bluetoothService,
    required WifiPrinterService wifiService,
    required ReceiptBuilder receiptBuilder,
    required TsplReceiptBuilder tsplBuilder,
  })  : _db = database,
        _bt = bluetoothService,
        _wifi = wifiService,
        _builder = receiptBuilder,
        _tspl = tsplBuilder;

  final AppDatabase _db;
  final BluetoothPrinterService _bt;
  final WifiPrinterService _wifi;
  final ReceiptBuilder _builder;
  final TsplReceiptBuilder _tspl;

  @override
  Future<Either<Failure, PrinterConfig?>> getConfig(int shopId) async {
    try {
      final row = await (_db.select(_db.printerConfigs)
            ..where((tbl) => tbl.shopId.equals(shopId))
            ..limit(1))
          .getSingleOrNull();
      if (row == null) return Either.right(null);
      return Either.right(_fromRow(row, shopId));
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PrinterConfig>> saveConfig(PrinterConfig config) async {
    try {
      final now = DateTime.now();
      final existing = await (_db.select(_db.printerConfigs)
            ..where((tbl) => tbl.shopId.equals(config.shopId))
            ..limit(1))
          .getSingleOrNull();

      final companion = PrinterConfigsCompanion(
        shopId: Value(config.shopId),
        type: Value(config.type.value),
        language: Value(config.language.value),
        tsplMedia: Value(config.tsplMedia.value),
        tsplGapMm: Value(config.tsplGapMm),
        tsplLabelHeightMm: Value(config.tsplLabelHeightMm),
        mode: Value(config.mode.value),
        paperSize: Value(config.paperSize.value),
        btDeviceName: Value(config.btDeviceName),
        btMacAddress: Value(config.btMacAddress),
        wifiName: Value(config.wifiName),
        wifiIp: Value(config.wifiIp),
        wifiPort: Value(config.wifiPort),
        useVietnamese: Value(config.useVietnamese),
        updatedAt: Value(now),
      );

      int id;
      if (existing == null) {
        id = await _db.into(_db.printerConfigs).insert(
              companion.copyWith(createdAt: Value(now)),
            );
      } else {
        id = existing.id;
        await (_db.update(_db.printerConfigs)
              ..where((tbl) => tbl.id.equals(existing.id)))
            .write(companion);
      }
      return Either.right(config.copyWith(id: id, updatedAt: now));
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<BluetoothDeviceInfo>>> scanPairedBluetoothDevices() async {
    try {
      final list = await _bt.getPairedDevices();
      return Either.right(list);
    } on Failure catch (f) {
      return Either.left(f);
    } catch (e) {
      return Either.left(PrinterFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> testConnection(PrinterConfig config) async {
    try {
      switch (config.mode) {
        case PrinterMode.bluetooth:
          final mac = config.btMacAddress ?? '';
          await _bt.sendOneShot(mac);
          break;
        case PrinterMode.wifi:
          await _wifi.testConnection(config.wifiIp ?? '', config.wifiPort);
          break;
      }
      return Either.right(unit);
    } on Failure catch (f) {
      return Either.left(f);
    } catch (e) {
      return Either.left(PrinterFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> printTest(PrinterConfig config) async {
    try {
      final bytes = config.language == PrinterLanguage.tspl
          ? await _tspl.buildTestPage(
              paperSize: config.paperSize,
              media: config.tsplMedia,
              gapMm: config.tsplGapMm,
              labelHeightMm: config.tsplLabelHeightMm,
            )
          : await _builder.buildTestPage(
              paperSize: config.paperSize,
              mode: config.mode,
            );
      await _send(config, bytes);
      return Either.right(unit);
    } on Failure catch (f) {
      return Either.left(f);
    } catch (e) {
      return Either.left(PrinterFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> printReceipt({
    required PrinterConfig config,
    required Receipt receipt,
  }) async {
    try {
      final bytes = config.language == PrinterLanguage.tspl
          ? await _tspl.buildReceipt(
              receipt: receipt,
              paperSize: config.paperSize,
              media: config.tsplMedia,
              gapMm: config.tsplGapMm,
              labelHeightMm: config.tsplLabelHeightMm,
              useVietnamese: config.useVietnamese,
            )
          : await _builder.buildReceipt(
              receipt: receipt,
              paperSize: config.paperSize,
              useVietnamese: config.useVietnamese,
            );
      await _send(config, bytes);
      return Either.right(unit);
    } on Failure catch (f) {
      return Either.left(f);
    } catch (e) {
      return Either.left(PrinterFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Unit>> printLabel({
    required PrinterConfig config,
    required Receipt receipt,
    required TsplLabelOptions options,
  }) async {
    try {
      final bytes = await _tspl.buildLabel(receipt: receipt, options: options, config: config, useVietnamese: config.useVietnamese);
      await _send(config, bytes);
      return Either.right(unit);
    } on Failure catch (f) {
      return Either.left(f);
    } catch (e) {
      return Either.left(PrinterFailure(e.toString()));
    }
  }

  Future<void> _send(PrinterConfig config, List<int> bytes) async {
    switch (config.mode) {
      case PrinterMode.bluetooth:
        await _bt.sendOneShot(config.btMacAddress ?? '', bytes: bytes);
        break;
      case PrinterMode.wifi:
        await _wifi.sendBytes(
          ip: config.wifiIp ?? '',
          port: config.wifiPort,
          bytes: bytes,
        );
        break;
    }
  }

  PrinterConfig _fromRow(db.PrinterConfig row, int shopId) {
    return PrinterConfig(
      id: row.id,
      shopId: row.shopId ?? shopId,
      type: PrinterTypeX.fromString(row.type),
      language: PrinterLanguageX.fromString(row.language),
      tsplMedia: TsplMediaTypeX.fromString(row.tsplMedia),
      tsplGapMm: row.tsplGapMm,
      tsplLabelHeightMm: row.tsplLabelHeightMm,
      mode: PrinterModeX.fromString(row.mode),
      paperSize: PrinterPaperSizeX.fromString(row.paperSize),
      btDeviceName: row.btDeviceName,
      btMacAddress: row.btMacAddress,
      wifiName: row.wifiName,
      wifiIp: row.wifiIp,
      wifiPort: row.wifiPort,
      useVietnamese: row.useVietnamese,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }
}
