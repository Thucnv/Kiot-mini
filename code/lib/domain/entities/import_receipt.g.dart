// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'import_receipt.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ImportReceiptImpl _$$ImportReceiptImplFromJson(Map<String, dynamic> json) =>
    _$ImportReceiptImpl(
      id: (json['id'] as num).toInt(),
      shopId: (json['shopId'] as num?)?.toInt(),
      receiptCode: json['receiptCode'] as String,
      supplier: json['supplier'] as String?,
      note: json['note'] as String?,
      totalAmount: (json['totalAmount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'completed',
      receiptDate: DateTime.parse(json['receiptDate'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items: (json['items'] as List<dynamic>?)
              ?.map(
                  (e) => ImportReceiptItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$ImportReceiptImplToJson(_$ImportReceiptImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shopId': instance.shopId,
      'receiptCode': instance.receiptCode,
      'supplier': instance.supplier,
      'note': instance.note,
      'totalAmount': instance.totalAmount,
      'status': instance.status,
      'receiptDate': instance.receiptDate.toIso8601String(),
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'items': instance.items,
    };

_$ImportReceiptItemImpl _$$ImportReceiptItemImplFromJson(
        Map<String, dynamic> json) =>
    _$ImportReceiptItemImpl(
      id: (json['id'] as num).toInt(),
      receiptId: (json['receiptId'] as num).toInt(),
      itemId: (json['itemId'] as num).toInt(),
      itemType: json['itemType'] as String,
      quantity: (json['quantity'] as num).toInt(),
      originalQuantity: (json['originalQuantity'] as num).toInt(),
      costPrice: (json['costPrice'] as num).toInt(),
      subtotal: (json['subtotal'] as num).toInt(),
      unit: json['unit'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      itemName: json['itemName'] as String?,
      itemSku: json['itemSku'] as String?,
    );

Map<String, dynamic> _$$ImportReceiptItemImplToJson(
        _$ImportReceiptItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'receiptId': instance.receiptId,
      'itemId': instance.itemId,
      'itemType': instance.itemType,
      'quantity': instance.quantity,
      'originalQuantity': instance.originalQuantity,
      'costPrice': instance.costPrice,
      'subtotal': instance.subtotal,
      'unit': instance.unit,
      'createdAt': instance.createdAt.toIso8601String(),
      'itemName': instance.itemName,
      'itemSku': instance.itemSku,
    };
