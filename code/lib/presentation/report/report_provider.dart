import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/report/report_notifier.dart';
import 'package:kiotpro_pos/presentation/report/report_state.dart';

final reportNotifierProvider =
    StateNotifierProvider<ReportNotifier, ReportState>((ref) {
  final useCase = ref.watch(getOrdersForReportUseCaseProvider);
  final database = ref.watch(appDatabaseProvider);
  final currentShop = ref.watch(authNotifierProvider).currentShop;

  if (currentShop == null) {
    throw Exception('No shop logged in');
  }

  return ReportNotifier(
    useCase: useCase,
    database: database,
    shopId: currentShop.id,
  );
});
