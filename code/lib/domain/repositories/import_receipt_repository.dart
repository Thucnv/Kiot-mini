import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart';
import 'package:kiotpro_pos/domain/entities/supplier.dart';

abstract class ImportReceiptRepository {
  Future<Either<Failure, ImportReceipt>> createImportReceipt(ImportReceipt receipt, int shopId);
  Future<Either<Failure, ImportReceipt>> updateImportReceipt(ImportReceipt receipt);
  Future<Either<Failure, List<ImportReceipt>>> getImportReceipts(int shopId);
  Future<Either<Failure, ImportReceipt?>> getImportReceiptById(int id);
  Future<Either<Failure, Unit>> deleteImportReceipt(int id);
  Future<Either<Failure, ImportReceipt>> partiallyCancelImportReceipt(int receiptId, List<ImportReceiptItem> itemsToCancel, String? reason);
  Future<Either<Failure, List<ImportReceipt>>> getImportReceiptsByDateRange(int shopId, DateTime startDate, DateTime endDate);
  
  // Supplier methods
  Future<Either<Failure, List<Supplier>>> getSuppliers(int shopId);
  Future<Either<Failure, Supplier>> createSupplier(Supplier supplier);
}
