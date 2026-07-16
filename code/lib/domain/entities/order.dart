import 'package:freezed_annotation/freezed_annotation.dart';

part 'order.freezed.dart';
part 'order.g.dart';

@freezed
class Order with _$Order {
  const factory Order({
    required int id,
    required int shopId,
    required String customerName,
    required String customerPhone,
    String? customerAddress,
    String? note,
    required int totalAmount,
    required int discount,
    @Default('amount') String discountType, // 'amount' or 'percent'
    @Default(0) int discountValue, // raw value
    @Default('paid') String paymentStatus,
    @Default(0) int paidAmount,
    @Default(0) int remainingAmount,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isSynced,
    required List<OrderItem> items,
    @Default('sale') String orderType, // 'sale' or 'debt_collection'
    int? parentOrderId,
    @Default('cash') String paymentMethod, // stored code: cash | transfer | card
    @Default([]) List<PaymentRecord> paymentHistory,
  }) = _Order;

  factory Order.fromJson(Map<String, dynamic> json) => _$OrderFromJson(json);
}

@freezed
class PaymentRecord with _$PaymentRecord {
  const factory PaymentRecord({
    required DateTime date,
    required int amount,
    required String method,
    required String note,
  }) = _PaymentRecord;

  factory PaymentRecord.fromJson(Map<String, dynamic> json) => _$PaymentRecordFromJson(json);
}

@freezed
class OrderItem with _$OrderItem {
  const factory OrderItem({
    required int id,
    required int orderId,
    required int productId,
    required String productName,
    required String productSku,
    @Default(1) int quantity,
    required int unitPrice,
    required int subtotal,
    String? unit,
    required DateTime createdAt,
    int? costPriceAtSale,
  }) = _OrderItem;

  factory OrderItem.fromJson(Map<String, dynamic> json) => _$OrderItemFromJson(json);
}

enum PaymentStatus {
  paid,
  partial,
  debt,
}

extension PaymentStatusX on PaymentStatus {
  String get value {
    switch (this) {
      case PaymentStatus.paid:
        return 'paid';
      case PaymentStatus.partial:
        return 'partial';
      case PaymentStatus.debt:
        return 'debt';
    }
  }

  static PaymentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'paid':
        return PaymentStatus.paid;
      case 'partial':
        return PaymentStatus.partial;
      case 'debt':
        return PaymentStatus.debt;
      default:
        return PaymentStatus.paid;
    }
  }
}
