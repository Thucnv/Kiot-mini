import 'package:kiotpro_pos/core/services/backup_scheduler.dart';
import 'package:kiotpro_pos/data/di/database_backup_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'backup_scheduler_provider.g.dart';

@riverpod
BackupScheduler backupScheduler(BackupSchedulerRef ref) {
  final repository = ref.watch(databaseBackupRepositoryProvider);
  return BackupScheduler(repository);
}
