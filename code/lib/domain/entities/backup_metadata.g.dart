// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'backup_metadata.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$BackupMetadataImpl _$$BackupMetadataImplFromJson(Map<String, dynamic> json) =>
    _$BackupMetadataImpl(
      username: json['username'] as String,
      backupPath: json['backupPath'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$$BackupMetadataImplToJson(
        _$BackupMetadataImpl instance) =>
    <String, dynamic>{
      'username': instance.username,
      'backupPath': instance.backupPath,
      'createdAt': instance.createdAt.toIso8601String(),
    };
