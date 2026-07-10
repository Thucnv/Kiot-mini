import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/domain/usecases/create_product_usecase.dart';
import 'package:kiotpro_pos/presentation/product/add_product_notifier.dart';
import 'package:kiotpro_pos/presentation/product/add_product_state.dart';

final createProductUseCaseProvider = Provider<CreateProductUseCase>((ref) {
  final repository = ref.watch(productRepositoryProvider);
  return CreateProductUseCase(repository);
});

final addProductNotifierProvider = StateNotifierProvider.autoDispose.family<AddProductNotifier, AddProductState, int>((ref, shopId) {
  return AddProductNotifier(
    createProductUseCase: ref.watch(createProductUseCaseProvider),
    productRepository: ref.watch(productRepositoryProvider),
    shopId: shopId,
  );
});

final addProductStateProvider = Provider.autoDispose.family<AddProductState, int>((ref, shopId) {
  return ref.watch(addProductNotifierProvider(shopId));
});
