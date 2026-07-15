import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/presentation/pos/pos_notifier.dart';
import 'package:kiotpro_pos/presentation/pos/pos_state.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';

import 'package:kiotpro_pos/presentation/pos/order_history_notifier.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_state.dart';

final posNotifierProvider = StateNotifierProvider<POSNotifier, POSState>((ref) {
  final getProductsUseCase = ref.watch(getProductsUseCaseProvider);
  final processOrderUseCase = ref.watch(processOrderWithRecipeUseCaseProvider);
  final currentShop = ref.watch(authNotifierProvider).currentShop;
  
  if (currentShop == null) {
    throw Exception('No shop logged in');
  }

  return POSNotifier(
    getProductsUseCase: getProductsUseCase,
    processOrderUseCase: processOrderUseCase,
    shopId: currentShop.id,
  );
});

final posStateProvider = Provider<POSState>((ref) {
  return ref.watch(posNotifierProvider);
});

final orderHistoryNotifierProvider = StateNotifierProvider<OrderHistoryNotifier, OrderHistoryState>((ref) {
  final getOrdersUseCase = ref.watch(getOrdersUseCaseProvider);
  final orderRepository = ref.watch(orderRepositoryProvider);
  final customerRepository = ref.watch(customerRepositoryProvider);
  final currentShop = ref.watch(authNotifierProvider).currentShop;
  
  if (currentShop == null) {
    throw Exception('No shop logged in');
  }
  
  return OrderHistoryNotifier(
    getOrdersUseCase: getOrdersUseCase,
    orderRepository: orderRepository,
    customerRepository: customerRepository,
    shopId: currentShop.id,
  );
});
