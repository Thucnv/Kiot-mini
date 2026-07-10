import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';

class GetProductsUseCase {
  final ProductRepository productRepository;

  GetProductsUseCase({required this.productRepository});

  Future<Either<Failure, List<Product>>> call(int shopId) {
    return productRepository.getProducts(shopId);
  }

  Future<Either<Failure, List<Product>>> search(int shopId, String query) {
    return productRepository.searchProducts(shopId, query);
  }
}
