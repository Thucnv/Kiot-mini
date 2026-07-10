import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart';

part 'product_group_state.freezed.dart';

@freezed
class ProductGroupState with _$ProductGroupState {
  const factory ProductGroupState({
    @Default([]) List<ProductGroup> groups,
    @Default(false) bool isLoading,
    @Default(false) bool isCreating,
    @Default(false) bool isUpdating,
    @Default(false) bool isDeleting,
    String? errorMessage,
  }) = _ProductGroupState;
}
