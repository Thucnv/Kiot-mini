// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ReceiptImpl _$$ReceiptImplFromJson(Map<String, dynamic> json) =>
    _$ReceiptImpl(
      storeName: json['storeName'] as String,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      receiptNumber: json['receiptNumber'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      customerName: json['customerName'] as String?,
      customerPhone: json['customerPhone'] as String?,
      items: (json['items'] as List<dynamic>?)
              ?.map((e) => ReceiptItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const <ReceiptItem>[],
      discount: (json['discount'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num).toInt(),
      paidAmount: (json['paidAmount'] as num?)?.toInt() ?? 0,
      remainingDebt: (json['remainingDebt'] as num?)?.toInt() ?? 0,
      footerMessage:
          json['footerMessage'] as String? ?? 'Cảm ơn quý khách. Hẹn gặp lại!',
      note: json['note'] as String?,
      title: json['title'] as String?,
      customerLabel: json['customerLabel'] as String?,
    );

Map<String, dynamic> _$$ReceiptImplToJson(_$ReceiptImpl instance) =>
    <String, dynamic>{
      'storeName': instance.storeName,
      'address': instance.address,
      'phone': instance.phone,
      'receiptNumber': instance.receiptNumber,
      'dateTime': instance.dateTime.toIso8601String(),
      'customerName': instance.customerName,
      'customerPhone': instance.customerPhone,
      'items': instance.items,
      'discount': instance.discount,
      'total': instance.total,
      'paidAmount': instance.paidAmount,
      'remainingDebt': instance.remainingDebt,
      'footerMessage': instance.footerMessage,
      'note': instance.note,
      'title': instance.title,
      'customerLabel': instance.customerLabel,
    };

_$ReceiptItemImpl _$$ReceiptItemImplFromJson(Map<String, dynamic> json) =>
    _$ReceiptItemImpl(
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      unitPrice: (json['unitPrice'] as num).toInt(),
      total: (json['total'] as num).toInt(),
      unit: json['unit'] as String?,
    );

Map<String, dynamic> _$$ReceiptItemImplToJson(_$ReceiptItemImpl instance) =>
    <String, dynamic>{
      'productName': instance.productName,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'total': instance.total,
      'unit': instance.unit,
    };
