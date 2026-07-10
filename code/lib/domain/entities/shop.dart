import 'package:freezed_annotation/freezed_annotation.dart';

part 'shop.freezed.dart';
part 'shop.g.dart';

@freezed
class Shop with _$Shop {
  const factory Shop({
    required int id,
    required String name,
    required String ownerName,
    required String phone,
    String? email,
    String? firebaseUid,
    String? address,
    String? logoPath,
    @Default(true) bool isActive,
    DateTime? createdAt,
  }) = _Shop;

  factory Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);
}
