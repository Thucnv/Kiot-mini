import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';

part 'pos_state.freezed.dart';

@freezed
class POSState with _$POSState {
  const factory POSState({
    @Default([]) List<Product> products,
    @Default([]) List<CartItem> cartItems,
    @Default('') String searchQuery,
    @Default('') String customerName,
    @Default('') String customerPhone,
    @Default('amount') String discountType,
    @Default(0) int discount,
    @Default('paid') String paymentStatus,
    @Default('cash') String paymentMethod,
    @Default(0) int paidAmount,
    @Default('') String note,
    @Default(false) bool isLoading,
    @Default(false) bool isProcessingOrder,
    @Default('name_asc') String sortOrder,
    int? selectedGroupId,
    String? errorMessage,
  }) = _POSState;
}

@freezed
class CartItem with _$CartItem {
  const CartItem._();
  const factory CartItem({
    required Product product,
    @Default(1) int quantity,
  }) = _CartItem;

  int get subtotal => product.price * quantity;
}
