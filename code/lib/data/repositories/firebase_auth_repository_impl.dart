import 'package:firebase_auth/firebase_auth.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/domain/repositories/firebase_auth_repository.dart';

class FirebaseAuthRepositoryImpl implements FirebaseAuthRepository {
  final FirebaseAuth _firebaseAuth;

  FirebaseAuthRepositoryImpl(this._firebaseAuth);

  @override
  Future<Either<Failure, User>> register(String email, String password, Shop shop) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Right(credential.user!);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapFirebaseError(e)));
    } catch (e) {
      return Left(Failure('Đăng ký thất bại: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User>> login(String email, String password) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return Right(credential.user!);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapFirebaseError(e)));
    } catch (e) {
      return Left(Failure('Đăng nhập thất bại: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _firebaseAuth.signOut();
      return const Right(null);
    } catch (e) {
      return Left(Failure('Đăng xuất thất bại: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final user = _firebaseAuth.currentUser;
      return Right(user);
    } catch (e) {
      return Left(Failure('Lỗi khi lấy thông tin người dùng: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on FirebaseAuthException catch (e) {
      return Left(Failure(_mapFirebaseError(e)));
    } catch (e) {
      return Left(Failure('Gửi email reset mật khẩu thất bại: ${e.toString()}'));
    }
  }

  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'Không tìm thấy tài khoản với số điện thoại này';
      case 'wrong-password':
        return 'Mật khẩu không chính xác';
      case 'invalid-credential':
        return 'Số điện thoại hoặc mật khẩu không chính xác';
      case 'invalid-login-credentials':
        return 'Số điện thoại hoặc mật khẩu không chính xác';
      case 'email-already-in-use':
        return 'Số điện thoại này đã được đăng ký';
      case 'invalid-email':
        return 'Số điện thoại không hợp lệ';
      case 'weak-password':
        return 'Mật khẩu quá yếu (tối thiểu 6 ký tự)';
      case 'user-disabled':
        return 'Tài khoản đã bị vô hiệu hóa';
      case 'operation-not-allowed':
        return 'Email/Password authentication chưa được kích hoạt trong Firebase Console';
      case 'too-many-requests':
        return 'Quá nhiều yêu cầu, vui lòng thử lại sau';
      case 'network-request-failed':
        return 'Lỗi kết nối mạng, vui lòng kiểm tra internet';
      default:
        return 'Lỗi đăng nhập: ${e.message ?? 'Không xác định'}';
    }
  }
}
