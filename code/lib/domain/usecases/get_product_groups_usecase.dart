import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart';
import 'package:kiotpro_pos/domain/repositories/product_group_repository.dart';

class GetProductGroupsUseCase {
  final ProductGroupRepository _repository;

  GetProductGroupsUseCase(this._repository);

  Future<Either<Failure, List<ProductGroup>>> call(int shopId) {
    return _repository.getProductGroups(shopId);
  }
}
