// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$ShopImpl _$$ShopImplFromJson(Map<String, dynamic> json) => _$ShopImpl(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      ownerName: json['ownerName'] as String,
      phone: json['phone'] as String,
      email: json['email'] as String?,
      firebaseUid: json['firebaseUid'] as String?,
      address: json['address'] as String?,
      logoPath: json['logoPath'] as String?,
      isActive: json['isActive'] as bool? ?? true,
      createdAt: json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$ShopImplToJson(_$ShopImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'ownerName': instance.ownerName,
      'phone': instance.phone,
      'email': instance.email,
      'firebaseUid': instance.firebaseUid,
      'address': instance.address,
      'logoPath': instance.logoPath,
      'isActive': instance.isActive,
      'createdAt': instance.createdAt?.toIso8601String(),
    };
