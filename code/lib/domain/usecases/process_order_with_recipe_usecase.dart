import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/repositories/order_repository.dart';
import 'package:kiotpro_pos/domain/usecases/deduct_inventory_usecase.dart';

class ProcessOrderWithRecipeUseCase {
  final OrderRepository orderRepository;
  final DeductInventoryUseCase deductInventoryUseCase;

  ProcessOrderWithRecipeUseCase({
    required this.orderRepository,
    required this.deductInventoryUseCase,
  });

  Future<Either<Failure, Order>> call(Order order, int shopId) async {
    // Validation and inventory deduction are handled atomically in the repository transaction.
    // The transaction:
    //   1. Deducts product stock first (priority)
    //   2. Falls back to recipe materials for any remaining quantity
    //   3. Blocks the sale if neither product stock nor materials are sufficient
    final createResult = await orderRepository.createOrderWithInventoryDeduction(order, shopId, deductInventoryUseCase);

    return createResult.fold(
      (failure) => Either.left(failure),
      (createdOrder) => Either.right(createdOrder),
    );
  }
}
