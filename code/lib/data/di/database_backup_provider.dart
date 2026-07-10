import 'package:firebase_auth/firebase_auth.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/data/di/supabase_storage_provider.dart';
import 'package:kiotpro_pos/data/repositories/database_backup_repository_impl.dart';
import 'package:kiotpro_pos/domain/repositories/database_backup_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_backup_provider.g.dart';

@riverpod
DatabaseBackupRepository databaseBackupRepository(DatabaseBackupRepositoryRef ref) {
  final firebaseAuth = FirebaseAuth.instance;
  final supabaseStorage = ref.watch(supabaseStorageProvider);
  final appDatabase = ref.watch(appDatabaseProvider);
  
  return DatabaseBackupRepositoryImpl(
    firebaseAuth: firebaseAuth,
    supabaseStorage: supabaseStorage,
    appDatabase: appDatabase,
    onDatabaseRestored: () {
      ref.invalidate(appDatabaseProvider);
    },
  );
}
