// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$OrderImpl _$$OrderImplFromJson(Map<String, dynamic> json) => _$OrderImpl(
      id: (json['id'] as num).toInt(),
      shopId: (json['shopId'] as num).toInt(),
      customerName: json['customerName'] as String,
      customerPhone: json['customerPhone'] as String,
      customerAddress: json['customerAddress'] as String?,
      note: json['note'] as String?,
      totalAmount: (json['totalAmount'] as num).toInt(),
      discount: (json['discount'] as num).toInt(),
      discountType: json['discountType'] as String? ?? 'amount',
      discountValue: (json['discountValue'] as num?)?.toInt() ?? 0,
      paymentStatus: json['paymentStatus'] as String? ?? 'paid',
      paidAmount: (json['paidAmount'] as num?)?.toInt() ?? 0,
      remainingAmount: (json['remainingAmount'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      isSynced: json['isSynced'] as bool? ?? false,
      items: (json['items'] as List<dynamic>)
          .map((e) => OrderItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      orderType: json['orderType'] as String? ?? 'sale',
      parentOrderId: (json['parentOrderId'] as num?)?.toInt(),
      paymentMethod: json['paymentMethod'] as String? ?? 'Tiền mặt',
      paymentHistory: (json['paymentHistory'] as List<dynamic>?)
              ?.map((e) => PaymentRecord.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );

Map<String, dynamic> _$$OrderImplToJson(_$OrderImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shopId': instance.shopId,
      'customerName': instance.customerName,
      'customerPhone': instance.customerPhone,
      'customerAddress': instance.customerAddress,
      'note': instance.note,
      'totalAmount': instance.totalAmount,
      'discount': instance.discount,
      'discountType': instance.discountType,
      'discountValue': instance.discountValue,
      'paymentStatus': instance.paymentStatus,
      'paidAmount': instance.paidAmount,
      'remainingAmount': instance.remainingAmount,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'isSynced': instance.isSynced,
      'items': instance.items,
      'orderType': instance.orderType,
      'parentOrderId': instance.parentOrderId,
      'paymentMethod': instance.paymentMethod,
      'paymentHistory': instance.paymentHistory,
    };

_$PaymentRecordImpl _$$PaymentRecordImplFromJson(Map<String, dynamic> json) =>
    _$PaymentRecordImpl(
      date: DateTime.parse(json['date'] as String),
      amount: (json['amount'] as num).toInt(),
      method: json['method'] as String,
      note: json['note'] as String,
    );

Map<String, dynamic> _$$PaymentRecordImplToJson(_$PaymentRecordImpl instance) =>
    <String, dynamic>{
      'date': instance.date.toIso8601String(),
      'amount': instance.amount,
      'method': instance.method,
      'note': instance.note,
    };

_$OrderItemImpl _$$OrderItemImplFromJson(Map<String, dynamic> json) =>
    _$OrderItemImpl(
      id: (json['id'] as num).toInt(),
      orderId: (json['orderId'] as num).toInt(),
      productId: (json['productId'] as num).toInt(),
      productName: json['productName'] as String,
      productSku: json['productSku'] as String,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      unitPrice: (json['unitPrice'] as num).toInt(),
      subtotal: (json['subtotal'] as num).toInt(),
      unit: json['unit'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      costPriceAtSale: (json['costPriceAtSale'] as num?)?.toInt(),
    );

Map<String, dynamic> _$$OrderItemImplToJson(_$OrderItemImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'orderId': instance.orderId,
      'productId': instance.productId,
      'productName': instance.productName,
      'productSku': instance.productSku,
      'quantity': instance.quantity,
      'unitPrice': instance.unitPrice,
      'subtotal': instance.subtotal,
      'unit': instance.unit,
      'createdAt': instance.createdAt.toIso8601String(),
      'costPriceAtSale': instance.costPriceAtSale,
    };
