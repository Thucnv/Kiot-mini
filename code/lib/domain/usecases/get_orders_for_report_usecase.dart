import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/repositories/order_repository.dart';

class GetOrdersForReportUseCase {
  final OrderRepository _repository;

  GetOrdersForReportUseCase(this._repository);

  Future<Either<Failure, List<Order>>> call(
    int shopId, {
    DateTime? from,
    DateTime? to,
  }) async {
    return await _repository.getOrdersForReport(shopId, from: from, to: to);
  }
}
