import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/core/services/backup_scheduler.dart';
import 'package:kiotpro_pos/core/utils/email_utils.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';
import 'package:kiotpro_pos/domain/repositories/auth_repository.dart';
import 'package:kiotpro_pos/domain/repositories/firebase_auth_repository.dart';
import 'package:kiotpro_pos/presentation/auth/auth_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository Function() _authRepository;
  final FirebaseAuthRepository _firebaseAuthRepository;
  final BackupScheduler Function() _backupScheduler;
  static const String lastLoginPhoneKey = 'last_login_phone';

  AuthNotifier(this._authRepository, this._firebaseAuthRepository, this._backupScheduler) : super(const AuthState()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    state = state.copyWith(isLoading: true);
    final firebaseUserResult = await _firebaseAuthRepository.getCurrentUser();
    final shopResult = await _authRepository().getCurrentShop();
    firebaseUserResult.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (firebaseUser) {
        shopResult.fold(
          (failure) => state = state.copyWith(
            isLoading: false,
            firebaseUser: firebaseUser,
            email: firebaseUser?.email,
            error: failure.message,
          ),
          (shop) => state = state.copyWith(
            isLoading: false,
            firebaseUser: firebaseUser,
            email: firebaseUser?.email,
            currentShop: shop,
            isAuthenticated: firebaseUser != null && shop != null,
          ),
        );
      },
    );
  }

  Future<bool> login(String phone, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final emailResult = validateAndConvertPhone(phone);
    final email = emailResult.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return '';
      },
      (email) => email,
    );
    if (email.isEmpty) return false;

    final firebaseResult = await _firebaseAuthRepository.login(email, password);
    final firebaseUser = firebaseResult.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (user) => user,
    );
    if (firebaseUser == null) return false;

    final shopResult = await _authRepository().login(phone, password);

    final shop = shopResult.fold(
      (failure) {
        if (failure.message == 'Số điện thoại không tồn tại') {
          return null;
        }
        _firebaseAuthRepository.logout();
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (s) => s,
    );

    Shop? finalShop = shop;
    if (shop == null) {
      final metadataResult = await _backupScheduler().getLatestBackupMetadata();

      final hasBackup = metadataResult.fold(
        (failure) => false,
        (metadata) => metadata != null,
      );

      if (hasBackup) {
        final restoreResult = await _backupScheduler().restoreLatestBackup(username: phone);
        final restoreSuccess = restoreResult.fold(
          (failure) => false,
          (_) => true,
        );

        if (restoreSuccess) {
          await Future.delayed(const Duration(milliseconds: 500));
          final retryShopResult = await _authRepository().login(phone, password);

          final retryShop = retryShopResult.fold(
            (failure) {
              _firebaseAuthRepository.logout();
              state = state.copyWith(isLoading: false, error: failure.message);
              return null;
            },
            (s) => s,
          );
          finalShop = retryShop;
        }
      }

      if (finalShop == null) {
        state = state.copyWith(
          isLoading: false,
          firebaseUser: firebaseUser,
          email: email,
          showCreateShopConfirm: true,
        );
        return false;
      }
    }

    if (finalShop == null) return false;

    await _authRepository().updateFirebaseUid(finalShop.id, firebaseUser.uid);

    state = state.copyWith(
      isLoading: false,
      firebaseUser: firebaseUser,
      email: email,
      currentShop: finalShop,
      isAuthenticated: true,
    );
    await _saveLastLoginPhone(phone);
    return true;
  }

  Future<void> _saveLastLoginPhone(String phone) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(lastLoginPhoneKey, phone);
    } catch (_) {
    }
  }

  Future<bool> register(Shop shop, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    final emailResult = validateAndConvertPhone(shop.phone);
    final email = emailResult.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return '';
      },
      (email) => email,
    );
    if (email.isEmpty) return false;

    final firebaseResult = await _firebaseAuthRepository.register(email, password, shop);
    final firebaseUser = firebaseResult.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (user) => user,
    );
    if (firebaseUser == null) return false;

    final shopResult = await _authRepository().register(shop, password);
    final registeredShop = shopResult.fold(
      (failure) {
        _firebaseAuthRepository.logout();
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (s) => s,
    );
    if (registeredShop == null) return false;

    await _authRepository().updateFirebaseUid(registeredShop.id, firebaseUser.uid);

    state = state.copyWith(
      isLoading: false,
      firebaseUser: firebaseUser,
      email: email,
      currentShop: registeredShop,
      isAuthenticated: true,
    );
    triggerAutoBackup();
    return true;
  }

  Future<void> logout() async {
    await _firebaseAuthRepository.logout();
    await _authRepository().logout();
    state = const AuthState();
  }

  Future<bool> updateProfile(Shop shop) async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _authRepository().updateProfile(shop);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (updatedShop) {
        state = state.copyWith(
          isLoading: false,
          currentShop: updatedShop,
        );
        return true;
      },
    );
  }

  Future<bool> backupNow() async {
    final shop = state.currentShop;
    if (shop == null) {
      state = state.copyWith(error: 'Chưa có thông tin cửa hàng');
      return false;
    }

    state = state.copyWith(isLoading: true, error: null);
    final result = await _backupScheduler().backupNow(username: shop.phone, shop: shop);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        return true;
      },
    );
  }

  Future<bool> restoreLatestBackup() async {
    state = state.copyWith(isLoading: true, error: null);
    final shop = state.currentShop;
    if (shop == null) {
      state = state.copyWith(isLoading: false, error: 'Chưa có thông tin cửa hàng');
      return false;
    }
    final result = await _backupScheduler().restoreLatestBackup(username: shop.phone);
    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (_) {
        state = state.copyWith(isLoading: false);
        checkAuth();
        return true;
      },
    );
  }

  bool _autoBackupInFlight = false;
  bool _autoBackupPending = false;

  void triggerAutoBackup() {
    final shop = state.currentShop;
    if (shop == null || !state.isAuthenticated) return;
    if (_autoBackupInFlight) {
      _autoBackupPending = true;
      return;
    }
    _autoBackupInFlight = true;
    _backupScheduler()
        .backupNow(username: shop.phone, shop: shop)
        .whenComplete(() {
      _autoBackupInFlight = false;
      if (_autoBackupPending) {
        _autoBackupPending = false;
        Future.microtask(triggerAutoBackup);
      }
    });
  }

  Future<bool> confirmCreateShop(String phone) async {
    state = state.copyWith(isLoading: true, showCreateShopConfirm: false);
    final firebaseUser = state.firebaseUser;
    if (firebaseUser == null) {
      state = state.copyWith(isLoading: false, error: 'Không tìm thấy thông tin Firebase');
      return false;
    }

    final defaultShop = Shop(
      id: 0,
      name: 'Cửa hàng mới',
      ownerName: 'Chủ cửa hàng',
      phone: phone,
    );

    final registerResult = await _authRepository().register(defaultShop, '');
    final shop = registerResult.fold(
      (failure) {
        _firebaseAuthRepository.logout();
        state = state.copyWith(isLoading: false, error: failure.message);
        return null;
      },
      (s) => s,
    );

    if (shop == null) return false;

    await _authRepository().updateFirebaseUid(shop.id, firebaseUser.uid);

    state = state.copyWith(
      isLoading: false,
      firebaseUser: firebaseUser,
      email: firebaseUser.email,
      currentShop: shop,
      isAuthenticated: true,
      isNewUser: true,
      showCreateShopConfirm: false,
    );
    await _saveLastLoginPhone(phone);
    return true;
  }

  Future<void> cancelCreateShop() async {
    await _firebaseAuthRepository.logout();
    state = state.copyWith(
      isLoading: false,
      showCreateShopConfirm: false,
      error: 'Đã hủy tạo shop mới',
    );
  }
}
