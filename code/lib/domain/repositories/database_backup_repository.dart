import 'dart:typed_data';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/backup_metadata.dart';

abstract class DatabaseBackupRepository {
  Future<Either<Failure, void>> backupDatabase(String username, String shopName, DateTime syncTime);
  Future<Either<Failure, BackupMetadata?>> getLatestBackupMetadata();
  Future<Either<Failure, Uint8List>> downloadBackup(String backupPath);
  Future<Either<Failure, void>> restoreDatabase(Uint8List encryptedData, String username, String shopName, DateTime syncTime);
}
