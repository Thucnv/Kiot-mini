import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/repositories/product_group_repository.dart';

class DeleteProductGroupUseCase {
  final ProductGroupRepository _repository;

  DeleteProductGroupUseCase(this._repository);

  Future<Either<Failure, void>> call(int groupId) {
    return _repository.deleteProductGroup(groupId);
  }
}
