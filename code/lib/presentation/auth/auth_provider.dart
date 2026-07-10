import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/data/di/backup_scheduler_provider.dart';
import 'package:kiotpro_pos/data/di/firebase_auth_provider.dart';
import 'package:kiotpro_pos/data/repositories/auth_repository_impl.dart';
import 'package:kiotpro_pos/domain/repositories/auth_repository.dart';
import 'package:kiotpro_pos/presentation/auth/auth_notifier.dart';
import 'package:kiotpro_pos/presentation/auth/auth_state.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AuthRepositoryImpl(db);
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final firebaseAuthRepository = ref.watch(firebaseAuthRepositoryProvider);
  return AuthNotifier(
    () => ref.read(authRepositoryProvider),
    firebaseAuthRepository,
    () => ref.read(backupSchedulerProvider),
  );
});
