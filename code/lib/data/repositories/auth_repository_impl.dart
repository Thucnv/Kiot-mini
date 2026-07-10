import 'package:drift/drift.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:kiotpro_pos/data/datasources/local/seed_data.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/domain/repositories/auth_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AppDatabase _db;
  static const String _currentShopIdKey = 'current_shop_id';

  AuthRepositoryImpl(this._db);

  @override
  Future<Either<Failure, Shop>> login(String phone, String password) async {
    try {
      final query = _db.select(_db.shops)..where((t) => t.phone.equals(phone));
      final shopData = await query.getSingleOrNull();

      if (shopData == null) {
        return Left(const Failure('Số điện thoại không tồn tại'));
      }

      final shop = _mapShop(shopData);
      await _saveSession(shop.id);
      return Right(shop);
    } catch (e) {
      return Left(Failure('Đăng nhập thất bại: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Shop>> register(Shop shop, String password) async {
    try {
      final query = _db.select(_db.shops)..where((t) => t.phone.equals(shop.phone));
      final existing = await query.getSingleOrNull();
      if (existing != null) {
        return Left(const Failure('Số điện thoại đã được đăng ký'));
      }

      final id = await _db.into(_db.shops).insert(ShopsCompanion.insert(
        name: shop.name,
        ownerName: shop.ownerName,
        phone: shop.phone,
        email: Value(shop.email),
        address: Value(shop.address),
        logoPath: Value(shop.logoPath),
      ));

      final registeredShop = shop.copyWith(id: id);
      await _saveSession(id);

      await SeedData.seed(_db, id);

      return Right(registeredShop);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Shop?>> getCurrentShop() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt(_currentShopIdKey);
      if (id == null) return const Right(null);

      final query = _db.select(_db.shops)..where((t) => t.id.equals(id));
      final shopData = await query.getSingleOrNull();

      if (shopData == null) return const Right(null);
      return Right(_mapShop(shopData));
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_currentShopIdKey);
      return const Right(null);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Shop>> updateProfile(Shop shop) async {
    try {
      await (_db.update(_db.shops)..where((t) => t.id.equals(shop.id))).write(
        ShopsCompanion(
          name: Value(shop.name),
          ownerName: Value(shop.ownerName),
          phone: Value(shop.phone),
          email: Value(shop.email),
          address: Value(shop.address),
          logoPath: Value(shop.logoPath),
        ),
      );
      return Right(shop);
    } catch (e) {
      return Left(Failure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateFirebaseUid(int shopId, String firebaseUid) async {
    try {
      await (_db.update(_db.shops)..where((t) => t.id.equals(shopId))).write(
        ShopsCompanion(firebaseUid: Value(firebaseUid)),
      );
      return const Right(null);
    } catch (e) {
      return Left(Failure('Cập nhật Firebase UID thất bại: ${e.toString()}'));
    }
  }

  Shop _mapShop(ShopData data) {
    return Shop(
      id: data.id,
      name: data.name,
      ownerName: data.ownerName,
      phone: data.phone,
      email: data.email,
      firebaseUid: data.firebaseUid,
      address: data.address,
      logoPath: data.logoPath,
      createdAt: data.createdAt,
    );
  }

  Future<void> _saveSession(int id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_currentShopIdKey, id);
  }
}
