import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/data/repositories/customer_repository_impl.dart';
import 'package:kiotpro_pos/data/repositories/import_receipt_repository_impl.dart';
import 'package:kiotpro_pos/data/repositories/order_repository_impl.dart';
import 'package:kiotpro_pos/data/repositories/product_repository_impl.dart';
import 'package:kiotpro_pos/data/repositories/recipe_repository_impl.dart';
import 'package:kiotpro_pos/domain/repositories/customer_repository.dart';
import 'package:kiotpro_pos/domain/repositories/import_receipt_repository.dart';
import 'package:kiotpro_pos/domain/repositories/order_repository.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';
import 'package:kiotpro_pos/domain/repositories/recipe_repository.dart';
import 'package:kiotpro_pos/domain/usecases/get_products_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/process_order_with_recipe_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/deduct_inventory_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/get_orders_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/get_orders_for_report_usecase.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'injection_container.g.dart';

// Repository Providers
@riverpod
CustomerRepository customerRepository(CustomerRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return CustomerRepositoryImpl(database: database);
}

@riverpod
OrderRepository orderRepository(OrderRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return OrderRepositoryImpl(database: database);
}

@riverpod
ProductRepository productRepository(ProductRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return ProductRepositoryImpl(database: database);
}

@riverpod
RecipeRepository recipeRepository(RecipeRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return RecipeRepositoryImpl(database: database);
}

@riverpod
ImportReceiptRepository importReceiptRepository(ImportReceiptRepositoryRef ref) {
  final database = ref.watch(appDatabaseProvider);
  return ImportReceiptRepositoryImpl(database: database);
}

// Use Case Providers
@riverpod
GetProductsUseCase getProductsUseCase(GetProductsUseCaseRef ref) {
  final productRepository = ref.watch(productRepositoryProvider);
  return GetProductsUseCase(productRepository: productRepository);
}

@riverpod
GetOrdersUseCase getOrdersUseCase(GetOrdersUseCaseRef ref) {
  final orderRepository = ref.watch(orderRepositoryProvider);
  return GetOrdersUseCase(orderRepository);
}

@riverpod
DeductInventoryUseCase deductInventoryUseCase(DeductInventoryUseCaseRef ref) {
  final recipeRepository = ref.watch(recipeRepositoryProvider);
  final productRepository = ref.watch(productRepositoryProvider);
  return DeductInventoryUseCase(
    recipeRepository: recipeRepository,
    productRepository: productRepository,
  );
}

@riverpod
ProcessOrderWithRecipeUseCase processOrderWithRecipeUseCase(ProcessOrderWithRecipeUseCaseRef ref) {
  final orderRepository = ref.watch(orderRepositoryProvider);
  final deductInventoryUseCase = ref.watch(deductInventoryUseCaseProvider);
  return ProcessOrderWithRecipeUseCase(
    orderRepository: orderRepository,
    deductInventoryUseCase: deductInventoryUseCase,
  );
}

@riverpod
GetOrdersForReportUseCase getOrdersForReportUseCase(GetOrdersForReportUseCaseRef ref) {
  final orderRepository = ref.watch(orderRepositoryProvider);
  return GetOrdersForReportUseCase(orderRepository);
}
