import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/customer.dart';

abstract class CustomerRepository {
  /// Lấy thông tin khách hàng theo SĐT trong 1 shop
  Future<Either<Failure, Customer?>> getCustomerByPhone(int shopId, String phone);

  /// Upsert (insert nếu chưa có, update nếu đã có) thông tin khách hàng
  Future<Either<Failure, Customer>> upsertCustomer(Customer customer);

  /// Kiểm tra xem SĐT đã tồn tại với một khách khác (khác phone hiện tại) không
  Future<Either<Failure, bool>> checkPhoneExistsForOtherCustomer(
    int shopId,
    String phone,
    String currentPhone,
  );

  /// Tìm khách hàng theo tên (dùng để gợi ý autocomplete khi nhập tên)
  Future<Either<Failure, List<Customer>>> searchCustomersByName(
    int shopId,
    String query,
  );
}
