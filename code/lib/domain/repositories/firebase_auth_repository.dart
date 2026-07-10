import 'package:firebase_auth/firebase_auth.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';

abstract class FirebaseAuthRepository {
  Future<Either<Failure, User>> register(String email, String password, Shop shop);
  Future<Either<Failure, User>> login(String email, String password);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, User?>> getCurrentUser();
  Future<Either<Failure, void>> resetPassword(String email);
}
