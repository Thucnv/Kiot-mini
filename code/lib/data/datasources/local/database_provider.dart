import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database_provider.g.dart';

@riverpod
AppDatabase appDatabase(AppDatabaseRef ref) {
  final db = AppDatabase.open();
  ref.onDispose(() {
    db.close();
  });
  return db;
}
