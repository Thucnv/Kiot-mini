import 'package:firebase_auth/firebase_auth.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/shop.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState({
    Shop? currentShop,
    User? firebaseUser,
    String? email,
    @Default(false) bool isLoading,
    String? error,
    @Default(false) bool isAuthenticated,
    @Default(false) bool isNewUser,
    @Default(false) bool showCreateShopConfirm,
  }) = _AuthState;
}
