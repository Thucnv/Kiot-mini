import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart';
import 'package:kiotpro_pos/domain/repositories/product_group_repository.dart';

class CreateProductGroupUseCase {
  final ProductGroupRepository _repository;

  CreateProductGroupUseCase(this._repository);

  Future<Either<Failure, ProductGroup>> call(ProductGroup group) {
    return _repository.createProductGroup(group);
  }
}
