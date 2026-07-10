// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'printer_config.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$PrinterConfigImpl _$$PrinterConfigImplFromJson(Map<String, dynamic> json) =>
    _$PrinterConfigImpl(
      id: (json['id'] as num).toInt(),
      shopId: (json['shopId'] as num).toInt(),
      type: $enumDecodeNullable(_$PrinterTypeEnumMap, json['type']) ??
          PrinterType.thermal,
      language:
          $enumDecodeNullable(_$PrinterLanguageEnumMap, json['language']) ??
              PrinterLanguage.escPos,
      tsplMedia:
          $enumDecodeNullable(_$TsplMediaTypeEnumMap, json['tsplMedia']) ??
              TsplMediaType.continuous,
      tsplGapMm: (json['tsplGapMm'] as num?)?.toDouble() ?? 3.0,
      tsplLabelHeightMm:
          (json['tsplLabelHeightMm'] as num?)?.toDouble() ?? 40.0,
      mode: $enumDecode(_$PrinterModeEnumMap, json['mode']),
      paperSize: $enumDecode(_$PrinterPaperSizeEnumMap, json['paperSize']),
      btDeviceName: json['btDeviceName'] as String?,
      btMacAddress: json['btMacAddress'] as String?,
      wifiName: json['wifiName'] as String?,
      wifiIp: json['wifiIp'] as String?,
      wifiPort: (json['wifiPort'] as num?)?.toInt() ?? 9100,
      useVietnamese: json['useVietnamese'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$$PrinterConfigImplToJson(_$PrinterConfigImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'shopId': instance.shopId,
      'type': _$PrinterTypeEnumMap[instance.type]!,
      'language': _$PrinterLanguageEnumMap[instance.language]!,
      'tsplMedia': _$TsplMediaTypeEnumMap[instance.tsplMedia]!,
      'tsplGapMm': instance.tsplGapMm,
      'tsplLabelHeightMm': instance.tsplLabelHeightMm,
      'mode': _$PrinterModeEnumMap[instance.mode]!,
      'paperSize': _$PrinterPaperSizeEnumMap[instance.paperSize]!,
      'btDeviceName': instance.btDeviceName,
      'btMacAddress': instance.btMacAddress,
      'wifiName': instance.wifiName,
      'wifiIp': instance.wifiIp,
      'wifiPort': instance.wifiPort,
      'useVietnamese': instance.useVietnamese,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$PrinterTypeEnumMap = {
  PrinterType.thermal: 'thermal',
  PrinterType.office: 'office',
};

const _$PrinterLanguageEnumMap = {
  PrinterLanguage.escPos: 'escPos',
  PrinterLanguage.tspl: 'tspl',
};

const _$TsplMediaTypeEnumMap = {
  TsplMediaType.continuous: 'continuous',
  TsplMediaType.gap: 'gap',
};

const _$PrinterModeEnumMap = {
  PrinterMode.bluetooth: 'bluetooth',
  PrinterMode.wifi: 'wifi',
};

const _$PrinterPaperSizeEnumMap = {
  PrinterPaperSize.mm58: 'mm58',
  PrinterPaperSize.mm80: 'mm80',
  PrinterPaperSize.a5: 'a5',
  PrinterPaperSize.a6: 'a6',
  PrinterPaperSize.a7: 'a7',
  PrinterPaperSize.a8: 'a8',
};

_$BluetoothDeviceInfoImpl _$$BluetoothDeviceInfoImplFromJson(
        Map<String, dynamic> json) =>
    _$BluetoothDeviceInfoImpl(
      name: json['name'] as String,
      macAddress: json['macAddress'] as String,
    );

Map<String, dynamic> _$$BluetoothDeviceInfoImplToJson(
        _$BluetoothDeviceInfoImpl instance) =>
    <String, dynamic>{
      'name': instance.name,
      'macAddress': instance.macAddress,
    };
