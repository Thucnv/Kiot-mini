import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';

abstract class OrderRepository {
  Future<Either<Failure, Order>> createOrder(Order order, int shopId);
  Future<Either<Failure, Order>> createOrderWithInventoryDeduction(Order order, int shopId, dynamic deductInventoryUseCase);
  Future<Either<Failure, List<Order>>> getOrders(int shopId);
  Future<Either<Failure, Order>> getOrderById(int id);
  Future<Either<Failure, Unit>> updatePaymentStatus(int orderId, String status, int paidAmount);
  Future<Either<Failure, List<Order>>> getOrdersByCustomerPhone(int shopId, String phone);
  Future<Either<Failure, Order>> updateOrder(Order order);
  Future<Either<Failure, Unit>> deleteOrder(int orderId);
  /// Report-specific: lấy đơn hàng type=sale, filter theo khoảng ngày
  Future<Either<Failure, List<Order>>> getOrdersForReport(int shopId, {DateTime? from, DateTime? to});
  /// Batch update tên + SĐT khách hàng trên toàn bộ đơn hàng cùng SĐT cũ
  Future<Either<Failure, Unit>> updateCustomerInfoByPhone(
    int shopId,
    String oldPhone,
    String newName,
    String newPhone,
  );
}
