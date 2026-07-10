import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';

part 'inventory_state.freezed.dart';

@freezed
class InventoryState with _$InventoryState {
  const factory InventoryState({
    @Default([]) List<Material> materials,
    @Default([]) List<Product> products,
    @Default(0) int totalMaterials,
    @Default(0) int totalProducts,
    @Default(0) int runningLowItems,
    @Default(0) int importsThisMonth,
    @Default(0) int inventoryValue,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _InventoryState;
}
