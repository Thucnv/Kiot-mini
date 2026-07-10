import 'package:freezed_annotation/freezed_annotation.dart';

part 'import_receipt.freezed.dart';
part 'import_receipt.g.dart';

@freezed
class ImportReceipt with _$ImportReceipt {
  const factory ImportReceipt({
    required int id,
    int? shopId,
    required String receiptCode,
    String? supplier,
    String? note,
    @Default(0) int totalAmount,
    @Default('completed') String status,
    required DateTime receiptDate,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default([]) List<ImportReceiptItem> items,
  }) = _ImportReceipt;

  factory ImportReceipt.fromJson(Map<String, dynamic> json) => _$ImportReceiptFromJson(json);
}

@freezed
class ImportReceiptItem with _$ImportReceiptItem {
  const factory ImportReceiptItem({
    required int id,
    required int receiptId,
    required int itemId,
    required String itemType,
    required int quantity,
    required int originalQuantity,
    required int costPrice,
    required int subtotal,
    required String unit,
    required DateTime createdAt,
    String? itemName,
    String? itemSku,
  }) = _ImportReceiptItem;

  factory ImportReceiptItem.fromJson(Map<String, dynamic> json) => _$ImportReceiptItemFromJson(json);
}
