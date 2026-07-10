import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/data/repositories/product_group_repository_impl.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/domain/usecases/create_product_group_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/delete_product_group_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/get_product_groups_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/update_product_group_usecase.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_notifier.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_state.dart';

final productGroupRepositoryProvider = Provider<ProductGroupRepositoryImpl>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return ProductGroupRepositoryImpl(database);
});

final getProductGroupsUseCaseProvider = Provider<GetProductGroupsUseCase>((ref) {
  final repository = ref.watch(productGroupRepositoryProvider);
  return GetProductGroupsUseCase(repository);
});

final createProductGroupUseCaseProvider = Provider<CreateProductGroupUseCase>((ref) {
  final repository = ref.watch(productGroupRepositoryProvider);
  return CreateProductGroupUseCase(repository);
});

final updateProductGroupUseCaseProvider = Provider<UpdateProductGroupUseCase>((ref) {
  final repository = ref.watch(productGroupRepositoryProvider);
  return UpdateProductGroupUseCase(repository);
});

final deleteProductGroupUseCaseProvider = Provider<DeleteProductGroupUseCase>((ref) {
  final repository = ref.watch(productGroupRepositoryProvider);
  return DeleteProductGroupUseCase(repository);
});

final productGroupNotifierProvider = StateNotifierProvider.family<ProductGroupNotifier, ProductGroupState, int>((ref, shopId) {
  return ProductGroupNotifier(
    getGroupsUseCase: ref.watch(getProductGroupsUseCaseProvider),
    createGroupUseCase: ref.watch(createProductGroupUseCaseProvider),
    updateGroupUseCase: ref.watch(updateProductGroupUseCaseProvider),
    deleteGroupUseCase: ref.watch(deleteProductGroupUseCaseProvider),
    shopId: shopId,
  );
});

final productGroupStateProvider = Provider.family<ProductGroupState, int>((ref, shopId) {
  return ref.watch(productGroupNotifierProvider(shopId));
});
