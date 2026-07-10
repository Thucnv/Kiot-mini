import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';

abstract class AuthRepository {
  Future<Either<Failure, Shop>> login(String phone, String password);
  Future<Either<Failure, Shop>> register(Shop shop, String password);
  Future<Either<Failure, Shop?>> getCurrentShop();
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, Shop>> updateProfile(Shop shop);
  Future<Either<Failure, void>> updateFirebaseUid(int shopId, String firebaseUid);
}
