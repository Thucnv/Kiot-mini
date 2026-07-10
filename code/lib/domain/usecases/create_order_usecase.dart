import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/repositories/order_repository.dart';
import 'package:kiotpro_pos/domain/repositories/recipe_repository.dart';

class CreateOrderUseCase {
  final OrderRepository orderRepository;
  final RecipeRepository recipeRepository;

  CreateOrderUseCase({
    required this.orderRepository,
    required this.recipeRepository,
  });

  Future<Either<Failure, Order>> call(Order order, int shopId) async {
    // Validate recipe availability for all items
    for (final item in order.items) {
      final recipeResult = await recipeRepository.getRecipeByProductId(item.productId);
      
      final validationFailure = await recipeResult.fold(
        (failure) async => failure,
        (recipe) async {
          if (recipe != null) {
            final validation = await recipeRepository.validateRecipeAvailability(
              item.productId,
              item.quantity,
            );
            return validation.fold(
              (failure) => failure,
              (_) => null,
            );
          }
          return null;
        },
      );
      
      if (validationFailure != null) {
        return Either.left(validationFailure);
      }
    }

    // Create order
    return await orderRepository.createOrder(order, shopId);
  }
}
