import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart';

abstract class ProductGroupRepository {
  Future<Either<Failure, List<ProductGroup>>> getProductGroups(int shopId);
  Future<Either<Failure, ProductGroup>> createProductGroup(ProductGroup group);
  Future<Either<Failure, ProductGroup>> updateProductGroup(ProductGroup group);
  Future<Either<Failure, void>> deleteProductGroup(int groupId);
  Future<Either<Failure, int>> getProductCount(int groupId);
}
