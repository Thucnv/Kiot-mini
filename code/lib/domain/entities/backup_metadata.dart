import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_metadata.freezed.dart';
part 'backup_metadata.g.dart';

@freezed
class BackupMetadata with _$BackupMetadata {
  const factory BackupMetadata({
    required String username,
    required String backupPath,
    required DateTime createdAt,
  }) = _BackupMetadata;

  factory BackupMetadata.fromJson(Map<String, dynamic> json) => _$BackupMetadataFromJson(json);
}
