/// Entity đại diện cho thông tin riêng của khách hàng.
/// Độc lập với đơn hàng — dùng để lưu ghi chú, địa chỉ, v.v.
class Customer {
  final int id;
  final int shopId;
  final String name;
  final String phone;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Customer({
    required this.id,
    required this.shopId,
    required this.name,
    required this.phone,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  Customer copyWith({
    int? id,
    int? shopId,
    String? name,
    String? phone,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Customer(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
