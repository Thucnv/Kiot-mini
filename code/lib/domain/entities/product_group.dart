import 'package:freezed_annotation/freezed_annotation.dart';

part 'product_group.freezed.dart';
part 'product_group.g.dart';

@freezed
class ProductGroup with _$ProductGroup {
  const factory ProductGroup({
    required int id,
    required String name,
    required int shopId,
    @Default(0) int productCount,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ProductGroup;

  factory ProductGroup.fromJson(Map<String, dynamic> json) => _$ProductGroupFromJson(json);
}
