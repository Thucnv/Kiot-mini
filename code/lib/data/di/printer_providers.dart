import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/data/datasources/printer/bluetooth_printer_service.dart';
import 'package:kiotpro_pos/data/datasources/printer/receipt_builder.dart';
import 'package:kiotpro_pos/data/datasources/printer/tspl_receipt_builder.dart';
import 'package:kiotpro_pos/data/datasources/printer/wifi_printer_service.dart';
import 'package:kiotpro_pos/data/repositories/printer_repository_impl.dart';
import 'package:kiotpro_pos/domain/repositories/printer_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'printer_providers.g.dart';

@riverpod
BluetoothPrinterService bluetoothPrinterService(BluetoothPrinterServiceRef ref) =>
    const BluetoothPrinterService();

@riverpod
WifiPrinterService wifiPrinterService(WifiPrinterServiceRef ref) =>
    const WifiPrinterService();

@riverpod
ReceiptBuilder receiptBuilder(ReceiptBuilderRef ref) => const ReceiptBuilder();

@riverpod
TsplReceiptBuilder tsplReceiptBuilder(TsplReceiptBuilderRef ref) =>
    const TsplReceiptBuilder();

@riverpod
PrinterRepository printerRepository(PrinterRepositoryRef ref) {
  return PrinterRepositoryImpl(
    database: ref.watch(appDatabaseProvider),
    bluetoothService: ref.watch(bluetoothPrinterServiceProvider),
    wifiService: ref.watch(wifiPrinterServiceProvider),
    receiptBuilder: ref.watch(receiptBuilderProvider),
    tsplBuilder: ref.watch(tsplReceiptBuilderProvider),
  );
}
