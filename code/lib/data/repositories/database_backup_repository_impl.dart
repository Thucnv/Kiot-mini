import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/crypto_utils.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/data/datasources/local/database.dart';
import 'package:kiotpro_pos/domain/entities/backup_metadata.dart';
import 'package:kiotpro_pos/domain/repositories/database_backup_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class DatabaseBackupRepositoryImpl implements DatabaseBackupRepository {
  final FirebaseAuth _firebaseAuth;
  final SupabaseStorageClient _supabaseStorage;
  final AppDatabase _appDatabase;
  final void Function()? _onDatabaseRestored;

  DatabaseBackupRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required SupabaseStorageClient supabaseStorage,
    required AppDatabase appDatabase,
    void Function()? onDatabaseRestored,
  })  : _firebaseAuth = firebaseAuth,
        _supabaseStorage = supabaseStorage,
        _appDatabase = appDatabase,
        _onDatabaseRestored = onDatabaseRestored;

  @override
  Future<Either<Failure, void>> backupDatabase(
    String username,
    String shopName,
    DateTime syncTime,
  ) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return Left(const Failure('Người dùng chưa đăng nhập'));
      }
      final uid = user.uid;

      final dbDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dbDir.path, 'kiotpro_pos.db');
      final dbFile = File(dbPath);
      if (!await dbFile.exists()) {
        return Left(const Failure('Không tìm thấy file database để sao lưu'));
      }

      final dbBytes = await dbFile.readAsBytes();
      final backupBytes = await _createBackupPayload(dbDir, dbBytes);

      final key = await CryptoUtils.deriveKey(username: username);

      final encryptedBytes = await CryptoUtils.encryptData(backupBytes, key);

      const bucketName = 'kiotpro_backups';
      final path = '${_backupUserFolder(username, uid)}/backups/kiotpro_pos_latest.enc';

      final fileOptions = FileOptions(
        contentType: 'application/octet-stream',
        upsert: true,
        metadata: {
          'username': username,
          'createdAt': DateTime.now().toIso8601String(),
        },
      );

      await _supabaseStorage.from(bucketName).uploadBinary(
        path,
        encryptedBytes,
        fileOptions: fileOptions,
      );
      return const Right(null);
    } on StorageException catch (e) {
      String errorMessage;
      if (e.message.contains('Not Found') || e.message.contains('Bucket not found')) {
        errorMessage = 'Supabase Storage bucket chưa được cấu hình. Vui lòng tạo bucket "kiotpro_backups" trong Supabase Console.';
      } else if (e.message.contains('permission') || e.message.contains('unauthorized')) {
        errorMessage = 'Không có quyền truy cập Supabase Storage. Vui lòng kiểm tra Storage Policies.';
      } else if (e.message.contains('quota')) {
        errorMessage = 'Đã vượt quá giới hạn lưu trữ Supabase Storage.';
      } else {
        errorMessage = 'Lỗi Supabase Storage: ${e.message}';
      }
      return Left(Failure(errorMessage));
    } catch (e) {
      return Left(Failure('Lỗi sao lưu database: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, BackupMetadata?>> getLatestBackupMetadata() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return Left(const Failure('Người dùng chưa đăng nhập'));
      }
      final uid = user.uid;

      const bucketName = 'kiotpro_backups';
      final folderPath = await _findBackupFolderPath(bucketName, uid);
      if (folderPath == null) {
        return const Right(null);
      }

      try {
        final response = await _supabaseStorage.from(bucketName).list(path: folderPath);
        final files = response;
        if (files.isEmpty) {
          return const Right(null);
        }

        final latestFile = files.firstWhere(
          (file) => file.name == 'kiotpro_pos_latest.enc',
          orElse: () => files.first,
        );

        final customMetadata = latestFile.metadata;
        if (customMetadata == null) {
          return const Right(null);
        }

        final createdAtStr = customMetadata['createdAt'] as String?;
        final createdAt = createdAtStr != null ? DateTime.parse(createdAtStr) : DateTime.now();

        final username = customMetadata['username'] as String? ?? '';

        return Right(BackupMetadata(
          username: username,
          backupPath: '$folderPath/${latestFile.name}',
          createdAt: createdAt,
        ));
      } on StorageException catch (e) {
        if (e.message.contains('Not Found') || e.message.contains('object-not-found')) {
          return const Right(null);
        }
        rethrow;
      }
    } catch (e) {
      return Left(Failure('Lỗi lấy metadata bản sao lưu mới nhất: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, Uint8List>> downloadBackup(String backupPath) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return Left(const Failure('Người dùng chưa đăng nhập'));
      }

      const bucketName = 'kiotpro_backups';
      final data = await _supabaseStorage.from(bucketName).download(backupPath);
      if (data == null) {
        return Left(const Failure('Bản sao lưu trống hoặc không tồn tại'));
      }
      return Right(data);
    } on StorageException catch (e) {
      if (e.message.contains('Not Found')) {
        return Left(const Failure('Bản sao lưu không tồn tại'));
      }
      return Left(Failure('Lỗi tải bản sao lưu: ${e.message}'));
    } catch (e) {
      return Left(Failure('Lỗi tải bản sao lưu: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, void>> restoreDatabase(
    Uint8List encryptedData,
    String username,
    String shopName,
    DateTime syncTime,
  ) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return Left(const Failure('Người dùng chưa đăng nhập'));
      }

      final key = await CryptoUtils.deriveKey(username: username);

      final decryptedData = await CryptoUtils.decryptData(encryptedData, key);

      final dbDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(dbDir.path, 'kiotpro_pos.db');
      final dbFile = File(dbPath);

      await _appDatabase.close();

      final restorePayload = await _readBackupPayload(decryptedData);

      if (await dbFile.exists()) {
        await dbFile.delete();
      }
      await dbFile.writeAsBytes(restorePayload.databaseBytes);
      await _restoreImageFiles(dbDir, restorePayload.images);

      _onDatabaseRestored?.call();

      return const Right(null);
    } catch (e) {
      return Left(Failure('Lỗi khôi phục database: ${e.toString()}'));
    }
  }

  Future<Uint8List> _createBackupPayload(Directory dbDir, Uint8List dbBytes) async {
    final images = <String, String>{};
    final files = dbDir.listSync().whereType<File>();
    for (final file in files) {
      final fileName = p.basename(file.path);
      if (!fileName.startsWith('img_')) continue;
      images[fileName] = base64Encode(await file.readAsBytes());
    }

    final payload = {
      'version': 2,
      'database': base64Encode(dbBytes),
      'images': images,
    };
    return Uint8List.fromList(utf8.encode(jsonEncode(payload)));
  }

  String _backupUserFolder(String username, String uid) {
    final normalizedUsername = username.trim().toLowerCase();
    final safeUsername = normalizedUsername
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    final prefix = safeUsername.isEmpty ? 'unknown_user' : safeUsername;
    return 'users/${prefix}_$uid';
  }

  Future<String?> _findBackupFolderPath(String bucketName, String uid) async {
    try {
      final folders = await _supabaseStorage.from(bucketName).list(path: 'users');
      for (final folder in folders) {
        if (folder.name.endsWith('_$uid')) {
          return 'users/${folder.name}/backups';
        }
      }
    } on StorageException catch (e) {
      if (!e.message.contains('Not Found') && !e.message.contains('object-not-found')) {
        rethrow;
      }
    }

    final legacyFolderPath = 'users/$uid/backups';
    try {
      final legacyFiles = await _supabaseStorage.from(bucketName).list(path: legacyFolderPath);
      if (legacyFiles.isNotEmpty) return legacyFolderPath;
    } on StorageException catch (e) {
      if (!e.message.contains('Not Found') && !e.message.contains('object-not-found')) {
        rethrow;
      }
    }
    return null;
  }

  Future<_BackupPayload> _readBackupPayload(Uint8List decryptedData) async {
    try {
      final payload = jsonDecode(utf8.decode(decryptedData));
      if (payload is! Map<String, dynamic> || payload['version'] != 2) {
        return _BackupPayload(databaseBytes: decryptedData, images: const {});
      }

      final database = payload['database'] as String?;
      final imagesValue = payload['images'];
      if (database == null || imagesValue is! Map<String, dynamic>) {
        return _BackupPayload(databaseBytes: decryptedData, images: const {});
      }

      final images = <String, Uint8List>{};
      for (final entry in imagesValue.entries) {
        final value = entry.value;
        if (value is String) {
          images[entry.key] = base64Decode(value);
        }
      }

      return _BackupPayload(
        databaseBytes: base64Decode(database),
        images: images,
      );
    } catch (_) {
      return _BackupPayload(databaseBytes: decryptedData, images: const {});
    }
  }

  Future<void> _restoreImageFiles(Directory dbDir, Map<String, Uint8List> images) async {
    for (final entry in images.entries) {
      final fileName = p.basename(entry.key);
      if (!fileName.startsWith('img_')) continue;
      final file = File(p.join(dbDir.path, fileName));
      await file.writeAsBytes(entry.value);
    }
  }
}

class _BackupPayload {
  final Uint8List databaseBytes;
  final Map<String, Uint8List> images;

  const _BackupPayload({
    required this.databaseBytes,
    required this.images,
  });
}
