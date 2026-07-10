import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';

part 'order_history_state.freezed.dart';

@freezed
class OrderHistoryState with _$OrderHistoryState {
  const factory OrderHistoryState({
    @Default([]) List<Order> orders,
    @Default(false) bool isLoading,
    String? errorMessage,
    @Default('') String searchQuery,
    @Default('Hôm nay') String selectedFilter,
    @Default('Mới nhất') String sortOrder,
    DateTime? customStartDate,
    DateTime? customEndDate,
  }) = _OrderHistoryState;
}
