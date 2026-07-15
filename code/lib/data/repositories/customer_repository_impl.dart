import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart' hide Customer;
import 'package:kiotpro_pos/domain/entities/customer.dart';
import 'package:kiotpro_pos/domain/repositories/customer_repository.dart';

class CustomerRepositoryImpl implements CustomerRepository {
  final AppDatabase database;

  CustomerRepositoryImpl({required this.database});

  @override
  Future<Either<Failure, Customer?>> getCustomerByPhone(
      int shopId, String phone) async {
    try {
      final query = database.select(database.customers)
        ..where((tbl) =>
            tbl.phone.equals(phone.trim()) & tbl.shopId.equals(shopId));
      final result = await query.getSingleOrNull();
      if (result == null) return Either.right(null);
      return Either.right(_mapToEntity(result));
    } catch (e) {
      return Either.left(
          DatabaseFailure('Failed to get customer: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Customer>> upsertCustomer(Customer customer) async {
    try {
      // Tìm bản ghi đã tồn tại theo phone + shopId
      final existing = await (database.select(database.customers)
            ..where((tbl) =>
                tbl.phone.equals(customer.phone.trim()) &
                tbl.shopId.equals(customer.shopId)))
          .getSingleOrNull();

      if (existing == null) {
        // INSERT
        final id = await database.into(database.customers).insert(
              CustomersCompanion.insert(
                shopId: Value(customer.shopId),
                name: customer.name,
                phone: customer.phone.trim(),
                note: Value(customer.note),
              ),
            );
        final inserted = customer.copyWith(
          id: id,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        return Either.right(inserted);
      } else {
        // UPDATE
        await (database.update(database.customers)
              ..where((tbl) => tbl.id.equals(existing.id)))
            .write(CustomersCompanion(
          name: Value(customer.name),
          phone: Value(customer.phone.trim()),
          note: Value(customer.note),
          updatedAt: Value(DateTime.now()),
        ));
        final updated = customer.copyWith(
          id: existing.id,
          createdAt: existing.createdAt,
          updatedAt: DateTime.now(),
        );
        return Either.right(updated);
      }
    } catch (e) {
      return Either.left(
          DatabaseFailure('Failed to upsert customer: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, bool>> checkPhoneExistsForOtherCustomer(
    int shopId,
    String phone,
    String currentPhone,
  ) async {
    try {
      // Nếu phone mới giống phone cũ thì không cần check
      if (phone.trim() == currentPhone.trim()) return Either.right(false);

      final query = database.select(database.customers)
        ..where((tbl) =>
            tbl.phone.equals(phone.trim()) & tbl.shopId.equals(shopId));
      final result = await query.getSingleOrNull();
      return Either.right(result != null);
    } catch (e) {
      return Either.left(
          DatabaseFailure('Failed to check phone: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, List<Customer>>> searchCustomersByName(
    int shopId,
    String query,
  ) async {
    try {
      final trimmed = query.trim();
      if (trimmed.isEmpty) return Either.right([]);

      final result = await (database.select(database.customers)
            ..where((tbl) =>
                tbl.shopId.equals(shopId) &
                tbl.name.like('%$trimmed%'))
            ..limit(10))
          .get();
      return Either.right(result.map(_mapToEntity).toList());
    } catch (e) {
      return Either.left(
          DatabaseFailure('Failed to search customer: ${e.toString()}'));
    }
  }

  Customer _mapToEntity(dynamic data) {
    return Customer(
      id: data.id,
      shopId: data.shopId ?? 0,
      name: data.name,
      phone: data.phone,
      note: data.note,
      createdAt: data.createdAt,
      updatedAt: data.updatedAt,
    );
  }
}
