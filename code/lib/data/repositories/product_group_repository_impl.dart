import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart' as entity;
import 'package:kiotpro_pos/domain/repositories/product_group_repository.dart';
import 'package:drift/drift.dart';

class ProductGroupRepositoryImpl implements ProductGroupRepository {
  final AppDatabase _database;

  ProductGroupRepositoryImpl(this._database);

  @override
  Future<Either<Failure, List<entity.ProductGroup>>> getProductGroups(int shopId) async {
    try {
      final groups = await (_database.select(_database.productGroups)
            ..where((tbl) => tbl.shopId.equals(shopId)))
          .get();
      
      final productGroups = groups.map((group) {
        return entity.ProductGroup(
          id: group.id,
          name: group.name,
          shopId: group.shopId ?? shopId,
          productCount: 0, // Will be updated separately
          createdAt: group.createdAt,
          updatedAt: group.updatedAt,
        );
      }).toList();

      // Get product count for each group
      for (var i = 0; i < productGroups.length; i++) {
        final count = await (_database.select(_database.products)
              ..where((tbl) => tbl.groupId.equals(productGroups[i].id)))
            .get();
        productGroups[i] = productGroups[i].copyWith(productCount: count.length);
      }

      return Either.right(productGroups);
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, entity.ProductGroup>> createProductGroup(entity.ProductGroup group) async {
    try {
      final id = await _database.into(_database.productGroups).insert(
        ProductGroupsCompanion(
          name: Value(group.name),
          shopId: Value(group.shopId),
        ),
      );
      
      return Either.right(group.copyWith(id: id));
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, entity.ProductGroup>> updateProductGroup(entity.ProductGroup group) async {
    try {
      await (_database.update(_database.productGroups)..where((tbl) => tbl.id.equals(group.id)))
          .write(
        ProductGroupsCompanion(
          name: Value(group.name),
        ),
      );
      
      return Either.right(group);
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProductGroup(int groupId) async {
    try {
      await (_database.delete(_database.productGroups)..where((tbl) => tbl.id.equals(groupId))).go();
      return Either.right(null);
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, int>> getProductCount(int groupId) async {
    try {
      final count = await (_database.select(_database.products)
            ..where((tbl) => tbl.groupId.equals(groupId)))
          .get();
      return Either.right(count.length);
    } catch (e) {
      return Either.left(DatabaseFailure(e.toString()));
    }
  }
}
