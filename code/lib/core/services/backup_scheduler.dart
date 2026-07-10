import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/backup_metadata.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/domain/repositories/database_backup_repository.dart';

class BackupScheduler {
  final DatabaseBackupRepository _backupRepository;

  BackupScheduler(this._backupRepository);

  Future<Either<Failure, void>> backupNow({
    required String username,
    required Shop shop,
    DateTime? syncTime,
  }) async {
    final time = syncTime ?? DateTime.now();
    final result = await _backupRepository.backupDatabase(username, shop.name, time);
    final failure = result.fold((failure) => failure, (_) => null);
    if (failure != null) return Left(failure);
    return const Right(null);
  }

  Future<Either<Failure, BackupMetadata?>> getLatestBackupMetadata() async {
    return _backupRepository.getLatestBackupMetadata();
  }

  Future<Either<Failure, void>> restoreLatestBackup({required String username}) async {
    final metadataResult = await _backupRepository.getLatestBackupMetadata();
    final metadataFailure = metadataResult.fold((failure) => failure, (_) => null);
    if (metadataFailure != null) return Left(metadataFailure);

    final metadata = metadataResult.fold((_) => null, (metadata) => metadata);
    if (metadata == null) {
      return Left(const Failure('Chưa có bản sao lưu để khôi phục'));
    }

    final downloadResult = await _backupRepository.downloadBackup(metadata.backupPath);
    final downloadFailure = downloadResult.fold((failure) => failure, (_) => null);
    if (downloadFailure != null) return Left(downloadFailure);

    final encryptedData = downloadResult.fold((_) => null, (encryptedData) => encryptedData);
    return _backupRepository.restoreDatabase(
      encryptedData!,
      username,
      '',
      DateTime.now(),
    );
  }
}
