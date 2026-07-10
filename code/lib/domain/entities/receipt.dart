import 'package:freezed_annotation/freezed_annotation.dart';

part 'receipt.freezed.dart';
part 'receipt.g.dart';

@freezed
class Receipt with _$Receipt {
  const factory Receipt({
    required String storeName,
    String? address,
    String? phone,
    required String receiptNumber,
    required DateTime dateTime,
    String? customerName,
    String? customerPhone,
    @Default(<ReceiptItem>[]) List<ReceiptItem> items,
    @Default(0) int discount,
    required int total,
    @Default(0) int paidAmount,
    @Default(0) int remainingDebt,
    @Default('Cảm ơn quý khách. Hẹn gặp lại!') String footerMessage,
    String? note,
    String? title,
    String? customerLabel,
  }) = _Receipt;

  factory Receipt.fromJson(Map<String, dynamic> json) =>
      _$ReceiptFromJson(json);
}

@freezed
class ReceiptItem with _$ReceiptItem {
  const factory ReceiptItem({
    required String productName,
    required int quantity,
    required int unitPrice,
    required int total,
    String? unit,
  }) = _ReceiptItem;

  factory ReceiptItem.fromJson(Map<String, dynamic> json) =>
      _$ReceiptItemFromJson(json);
}
